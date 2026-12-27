// JASHU: Tomb of the Eclipse — Cloudflare Worker + D1 Leaderboard API
// Zero external dependencies. Uses Web Crypto (SHA-256 + CSPRNG).
// Never logs bearer tokens, auth headers, or token_hash values.

const TOTAL_LEVELS = 16;
const MAX_PAGE_LIMIT = 100;
const DEFAULT_PAGE_LIMIT = 25;
const MAX_HEARTBEAT_DELTA_SEC = 120.0;
const MAX_LEVEL_SECONDS = 86400.0;
const DEFAULT_MIN_LEVEL_SECONDS = 25.0;
const CLOCK_SKEW_TOLERANCE_SEC = 15.0;

const VALID_DIFFICULTIES = new Set(["easy", "medium", "hard"]);
const VALID_PLATFORMS = new Set(["windows", "android", "web", "linux", "macos", "ios", "unknown"]);
const NICKNAME_RE = /^[A-Za-z0-9_]{3,16}$/;

const RESERVED_NAMES = new Set([
	"admin", "administrator", "root", "system", "server", "moderator", "mod",
	"staff", "official", "developer", "dev", "support", "helpdesk", "owner",
	"gm", "gamemaster", "null", "undefined", "anonymous", "guest", "bot",
	"jashu_dev", "jashuraj_admin", "eclipse_admin",
]);

const PROFANITY_SUBSTRINGS = [
	"fuck", "shit", "bitch", "asshole", "bastard", "cunt", "nigger", "nigga",
	"faggot", "whore", "slut", "rape", "nazi", "hitler",
];

function nowIso(env) {
	if (env && typeof env.__NOW_MS === "function") {
		return new Date(env.__NOW_MS()).toISOString();
	}
	return new Date().toISOString();
}

function nowMs(env) {
	if (env && typeof env.__NOW_MS === "function") {
		return env.__NOW_MS();
	}
	return Date.now();
}

function getCorsHeaders(env) {
	const origin = (env && env.ALLOWED_ORIGIN) ? env.ALLOWED_ORIGIN : "*";
	return {
		"Access-Control-Allow-Origin": origin,
		"Access-Control-Allow-Methods": "GET, POST, OPTIONS",
		"Access-Control-Allow-Headers": "Content-Type, Authorization, Idempotency-Key",
		"Access-Control-Max-Age": "86400",
		"X-Content-Type-Options": "nosniff",
		"Cache-Control": "no-store",
	};
}

function jsonResp(status, body, env) {
	return new Response(JSON.stringify(body), {
		status,
		headers: {
			"Content-Type": "application/json; charset=utf-8",
			...getCorsHeaders(env),
		},
	});
}

function errorResp(status, code, message, env, extra = null) {
	const payload = { ok: false, error: { code, message } };
	if (extra && typeof extra === "object") {
		payload.error.details = extra;
	}
	return jsonResp(status, payload, env);
}

async function sha256Hex(text) {
	const enc = new TextEncoder().encode(text);
	const buf = await crypto.subtle.digest("SHA-256", enc);
	const bytes = new Uint8Array(buf);
	let hex = "";
	for (let i = 0; i < bytes.length; i++) {
		hex += bytes[i].toString(16).padStart(2, "0");
	}
	return hex;
}

function randomHex(byteLen) {
	const bytes = new Uint8Array(byteLen);
	crypto.getRandomValues(bytes);
	let hex = "";
	for (let i = 0; i < bytes.length; i++) {
		hex += bytes[i].toString(16).padStart(2, "0");
	}
	return hex;
}

function validateNickname(raw) {
	if (typeof raw !== "string") {
		return { ok: false, code: "INVALID_NICKNAME", message: "Nickname must be text." };
	}
	const trimmed = raw.trim();
	// Reject HTML/script tags, control characters, and deceptive/non-ASCII Unicode.
	if (/[\u0000-\u001F\u007F-\u009F]/.test(raw) || /<|>|script/i.test(trimmed)) {
		return { ok: false, code: "INVALID_CHARACTERS", message: "Nickname contains disallowed characters." };
	}
	if (!/^[\x20-\x7E]*$/.test(raw)) {
		return { ok: false, code: "NON_ASCII_NICKNAME", message: "Use only English letters, numbers, and underscores." };
	}
	if (trimmed.length < 3 || trimmed.length > 16) {
		return { ok: false, code: "NICKNAME_LENGTH", message: "Nickname must be 3 to 16 characters." };
	}
	if (!NICKNAME_RE.test(trimmed)) {
		return { ok: false, code: "INVALID_FORMAT", message: "Use only letters, numbers, and underscores." };
	}
	const normalized = trimmed.toLowerCase();
	if (RESERVED_NAMES.has(normalized)) {
		return { ok: false, code: "RESERVED_NAME", message: "That name is reserved." };
	}
	const squashed = normalized.replace(/_/g, "");
	for (const bad of PROFANITY_SUBSTRINGS) {
		if (squashed.includes(bad)) {
			return { ok: false, code: "PROFANE_NAME", message: "Please choose a respectful explorer name." };
		}
	}
	return { ok: true, display_name: trimmed, normalized_name: normalized };
}

function parseBearer(request) {
	const h = request.headers.get("Authorization") || "";
	if (!h.startsWith("Bearer ")) {
		return null;
	}
	const tok = h.slice(7).trim();
	if (tok.length < 16 || tok.length > 256 || !/^[A-Za-z0-9._-]+$/.test(tok)) {
		return null;
	}
	return tok;
}

async function authenticatePlayer(request, env) {
	const token = parseBearer(request);
	if (!token) {
		return { ok: false, status: 401, code: "AUTH_REQUIRED", message: "Authentication token required." };
	}
	const tokenHash = await sha256Hex(token);
	const player = await env.DB.prepare(
		"SELECT player_id, display_name, normalized_name, token_expires_at, registered_at, last_seen, account_status FROM players WHERE token_hash = ?"
	).bind(tokenHash).first();
	if (!player) {
		return { ok: false, status: 401, code: "INVALID_TOKEN", message: "Invalid authentication token." };
	}
	if (player.account_status !== "active") {
		return { ok: false, status: 403, code: "ACCOUNT_INACTIVE", message: "Account is not active." };
	}
	const expMs = Date.parse(player.token_expires_at);
	if (!Number.isFinite(expMs) || expMs <= nowMs(env)) {
		return { ok: false, status: 401, code: "TOKEN_EXPIRED", message: "Session token expired. Please re-authenticate." };
	}
	const ts = nowIso(env);
	await env.DB.prepare("UPDATE players SET last_seen = ? WHERE player_id = ?").bind(ts, player.player_id).run();
	player.last_seen = ts;
	return { ok: true, player };
}

async function checkRateLimit(env, bucketKey, maxPerMin) {
	const t = nowMs(env);
	const windowMs = 60_000;
	const row = await env.DB.prepare(
		"SELECT window_start_ms, count FROM rate_limits WHERE bucket_key = ?"
	).bind(bucketKey).first();
	if (!row || (t - Number(row.window_start_ms)) >= windowMs) {
		await env.DB.prepare(
			"INSERT INTO rate_limits (bucket_key, window_start_ms, count) VALUES (?, ?, 1) " +
			"ON CONFLICT(bucket_key) DO UPDATE SET window_start_ms = excluded.window_start_ms, count = 1"
		).bind(bucketKey, t).run();
		return true;
	}
	const nextCount = Number(row.count) + 1;
	if (nextCount > maxPerMin) {
		return false;
	}
	await env.DB.prepare("UPDATE rate_limits SET count = ? WHERE bucket_key = ?").bind(nextCount, bucketKey).run();
	return true;
}

async function readIdempotency(env, scopeKey) {
	if (!scopeKey) return null;
	const row = await env.DB.prepare(
		"SELECT response_status, response_body FROM idempotency_keys WHERE scope_key = ?"
	).bind(scopeKey).first();
	if (!row) return null;
	return { status: Number(row.response_status), body: JSON.parse(row.response_body) };
}

async function saveIdempotency(env, scopeKey, playerId, endpoint, status, bodyObj) {
	if (!scopeKey) return;
	await env.DB.prepare(
		"INSERT OR IGNORE INTO idempotency_keys (scope_key, player_id, endpoint, response_status, response_body, created_at) " +
		"VALUES (?, ?, ?, ?, ?, ?)"
	).bind(scopeKey, playerId || null, endpoint, status, JSON.stringify(bodyObj), nowIso(env)).run();
}

function getIdemHeader(request) {
	const k = (request.headers.get("Idempotency-Key") || "").trim();
	if (!k) return null;
	if (k.length > 128 || !/^[A-Za-z0-9_.:-]+$/.test(k)) return null;
	return k;
}

async function parseJsonBody(request) {
	try {
		const raw = await request.text();
		if (!raw) return { ok: true, data: {} };
		if (raw.length > 16384) return { ok: false, message: "Request payload too large." };
		const parsed = JSON.parse(raw);
		if (!parsed || typeof parsed !== "object" || Array.isArray(parsed)) {
			return { ok: false, message: "Expected JSON object body." };
		}
		return { ok: true, data: parsed };
	} catch {
		return { ok: false, message: "Malformed JSON body." };
	}
}

function clampNonNegInt(val, maxVal = 100000) {
	const n = Number(val);
	if (!Number.isFinite(n)) return 0;
	return Math.max(0, Math.min(maxVal, Math.floor(n)));
}

function minLevelSeconds(env, levelNum) {
	if (env && env.ENVIRONMENT === "test" && env.TEST_MIN_LEVEL_SECONDS !== undefined) {
		return Math.max(0, Number(env.TEST_MIN_LEVEL_SECONDS));
	}
	if (levelNum === 1 || levelNum === 2) return 20.0;
	return DEFAULT_MIN_LEVEL_SECONDS;
}

function parsePagination(url) {
	const page = Math.max(1, Math.floor(Number(url.searchParams.get("page") || 1)) || 1);
	const rawLimit = Math.floor(Number(url.searchParams.get("limit") || DEFAULT_PAGE_LIMIT)) || DEFAULT_PAGE_LIMIT;
	const limit = Math.max(1, Math.min(MAX_PAGE_LIMIT, rawLimit));
	const search = (url.searchParams.get("search") || "").trim().toLowerCase().slice(0, 16);
	return { page, limit, offset: (page - 1) * limit, search };
}

function sanitizeSearchLike(q) {
	return `%${q.replace(/[%_\\]/g, "\\$&")}%`;
}

async function accrueRunActiveTime(env, run, currentMs) {
	if (!run || Number(run.is_paused) === 1 || run.completion_status !== "in_progress") {
		return { deltaSec: 0, newRunTracked: Number(run ? run.server_tracked_seconds : 0) };
	}
	const lastMs = Date.parse(run.last_heartbeat_at || run.start_timestamp);
	let deltaSec = 0;
	if (Number.isFinite(lastMs) && currentMs > lastMs) {
		deltaSec = Math.min(MAX_HEARTBEAT_DELTA_SEC, (currentMs - lastMs) / 1000.0);
	}
	const newRunTracked = Number(run.server_tracked_seconds) + deltaSec;
	const isoNow = new Date(currentMs).toISOString();
	await env.DB.prepare(
		"UPDATE campaign_runs SET server_tracked_seconds = ?, last_heartbeat_at = ? WHERE run_id = ?"
	).bind(newRunTracked, isoNow, run.run_id).run();

	// Also accrue active interval onto the currently active level result if one is open.
	const openLvl = await env.DB.prepare(
		"SELECT result_id, last_resume_at, start_timestamp, server_tracked_seconds FROM level_results " +
		"WHERE run_id = ? AND completion_status = 'in_progress' ORDER BY level_number DESC LIMIT 1"
	).bind(run.run_id).first();
	if (openLvl) {
		const lvlLastMs = Date.parse(openLvl.last_resume_at || openLvl.start_timestamp);
		let lvlDelta = 0;
		if (Number.isFinite(lvlLastMs) && currentMs > lvlLastMs) {
			lvlDelta = Math.min(MAX_HEARTBEAT_DELTA_SEC, (currentMs - lvlLastMs) / 1000.0);
		}
		await env.DB.prepare(
			"UPDATE level_results SET server_tracked_seconds = ?, last_resume_at = ? WHERE result_id = ?"
		).bind(Number(openLvl.server_tracked_seconds) + lvlDelta, isoNow, openLvl.result_id).run();
	}
	return { deltaSec, newRunTracked };
}

async function computeFastestRows(env) {
	const res = await env.DB.prepare(`
		WITH best_runs AS (
			SELECT
				r.run_id,
				r.player_id,
				p.display_name,
				p.normalized_name,
				r.total_active_seconds,
				r.completion_timestamp,
				r.difficulty,
				r.deaths,
				r.retries,
				r.shards,
				r.game_version,
				r.platform,
				r.verification_status,
				ROW_NUMBER() OVER (
					PARTITION BY r.player_id
					ORDER BY r.total_active_seconds ASC, r.completion_timestamp ASC, r.deaths ASC, r.retries ASC, r.run_id ASC
				) AS rn
			FROM campaign_runs r
			JOIN players p ON p.player_id = r.player_id
			WHERE r.completion_status = 'completed'
				AND r.verification_status = 'verified'
				AND r.levels_completed = ?
				AND p.account_status = 'active'
		)
		SELECT
			ROW_NUMBER() OVER (
				ORDER BY total_active_seconds ASC, completion_timestamp ASC, deaths ASC, retries ASC, player_id ASC
			) AS rank,
			run_id, player_id, display_name, normalized_name,
			total_active_seconds, completion_timestamp, difficulty,
			deaths, retries, shards, game_version, platform, verification_status
		FROM best_runs
		WHERE rn = 1
		ORDER BY rank ASC
	`).bind(TOTAL_LEVELS).all();
	return res.results || [];
}

async function computeFirstFinisherRows(env) {
	const res = await env.DB.prepare(`
		WITH first_runs AS (
			SELECT
				r.run_id,
				r.player_id,
				p.display_name,
				p.normalized_name,
				r.completion_timestamp,
				r.total_active_seconds,
				r.difficulty,
				r.deaths,
				r.retries,
				r.shards,
				r.verification_status,
				ROW_NUMBER() OVER (
					PARTITION BY r.player_id
					ORDER BY r.completion_timestamp ASC, r.total_active_seconds ASC, r.run_id ASC
				) AS rn
			FROM campaign_runs r
			JOIN players p ON p.player_id = r.player_id
			WHERE r.completion_status = 'completed'
				AND r.verification_status = 'verified'
				AND r.levels_completed = ?
				AND r.completion_timestamp IS NOT NULL
				AND p.account_status = 'active'
		)
		SELECT
			ROW_NUMBER() OVER (
				ORDER BY completion_timestamp ASC, total_active_seconds ASC, player_id ASC
			) AS rank,
			run_id, player_id, display_name, normalized_name,
			completion_timestamp, total_active_seconds, difficulty,
			deaths, retries, shards, verification_status
		FROM first_runs
		WHERE rn = 1
		ORDER BY rank ASC
	`).bind(TOTAL_LEVELS).all();
	return res.results || [];
}

async function computeLevelBoardRows(env, levelNum) {
	const res = await env.DB.prepare(`
		WITH best_lvl AS (
			SELECT
				lr.result_id,
				lr.run_id,
				lr.player_id,
				p.display_name,
				p.normalized_name,
				lr.level_number,
				lr.active_play_seconds,
				lr.completion_timestamp,
				lr.attempts,
				lr.deaths,
				lr.retries,
				lr.shard_collected,
				lr.verification_status,
				r.difficulty,
				ROW_NUMBER() OVER (
					PARTITION BY lr.player_id
					ORDER BY lr.active_play_seconds ASC, lr.completion_timestamp ASC, lr.deaths ASC, lr.retries ASC, lr.result_id ASC
				) AS rn
			FROM level_results lr
			JOIN campaign_runs r ON r.run_id = lr.run_id
			JOIN players p ON p.player_id = lr.player_id
			WHERE lr.level_number = ?
				AND lr.completion_status = 'completed'
				AND lr.verification_status = 'verified'
				AND p.account_status = 'active'
		)
		SELECT
			ROW_NUMBER() OVER (
				ORDER BY active_play_seconds ASC, completion_timestamp ASC, deaths ASC, retries ASC, player_id ASC
			) AS rank,
			result_id, run_id, player_id, display_name, normalized_name,
			level_number, active_play_seconds, completion_timestamp,
			attempts, deaths, retries, shard_collected, difficulty, verification_status
		FROM best_lvl
		WHERE rn = 1
		ORDER BY rank ASC
	`).bind(levelNum).all();
	return res.results || [];
}

function stripInternalBoardFields(row) {
	const out = { ...row };
	delete out.normalized_name;
	delete out.token_hash;
	return out;
}

function paginateAndFindSelf(allRows, page, limit, search, selfPlayerId) {
	const filtered = search
		? allRows.filter((r) => String(r.normalized_name || "").includes(search))
		: allRows;
	// Global board caps standard view at top 100 while still returning my_entry outside top 100.
	const capped = search ? filtered : filtered.slice(0, MAX_PAGE_LIMIT);
	const offset = (page - 1) * limit;
	const entries = capped.slice(offset, offset + limit).map(stripInternalBoardFields);
	const myRaw = selfPlayerId ? allRows.find((r) => r.player_id === selfPlayerId) : null;
	return {
		entries,
		total: capped.length,
		total_ranked_players: allRows.length,
		page,
		limit,
		my_entry: myRaw ? stripInternalBoardFields(myRaw) : null,
	};
}

async function handleRegister(request, env) {
	const idem = getIdemHeader(request);
	const ip = request.headers.get("CF-Connecting-IP") || request.headers.get("X-Forwarded-For") || "local";
	const regLimit = Number((env && env.REGISTER_LIMIT_PER_MIN) || 20);
	const allowed = await checkRateLimit(env, `reg:${ip}`, regLimit);
	if (!allowed) {
		return errorResp(429, "RATE_LIMITED", "Too many registration attempts. Try again shortly.", env);
	}
	const scopeKey = idem ? `register:${idem}` : null;
	if (scopeKey) {
		const cached = await readIdempotency(env, scopeKey);
		if (cached) {
			return jsonResp(cached.status, cached.body, env);
		}
	}
	const body = await parseJsonBody(request);
	if (!body.ok) {
		return errorResp(400, "INVALID_JSON", body.message, env);
	}
	const nickCheck = validateNickname(body.data.nickname ?? body.data.display_name);
	if (!nickCheck.ok) {
		return errorResp(400, nickCheck.code, nickCheck.message, env);
	}
	const existing = await env.DB.prepare(
		"SELECT player_id FROM players WHERE normalized_name = ?"
	).bind(nickCheck.normalized_name).first();
	if (existing) {
		return errorResp(409, "NICKNAME_TAKEN", "That explorer name is already taken.", env);
	}
	const playerId = "plr_" + randomHex(12);
	const rawToken = "jsh_" + randomHex(32);
	const tokenHash = await sha256Hex(rawToken);
	const ttlDays = Math.max(1, Math.min(365, Number((env && env.TOKEN_TTL_DAYS) || 90)));
	const tMs = nowMs(env);
	const registeredAt = new Date(tMs).toISOString();
	const expiresAt = new Date(tMs + ttlDays * 86400_000).toISOString();
	try {
		await env.DB.prepare(
			"INSERT INTO players (player_id, display_name, normalized_name, token_hash, token_expires_at, registered_at, last_seen, account_status) " +
			"VALUES (?, ?, ?, ?, ?, ?, ?, 'active')"
		).bind(playerId, nickCheck.display_name, nickCheck.normalized_name, tokenHash, expiresAt, registeredAt, registeredAt).run();
	} catch (err) {
		const msg = String(err && err.message || "");
		if (msg.includes("UNIQUE") || msg.includes("constraint")) {
			return errorResp(409, "NICKNAME_TAKEN", "That explorer name is already taken.", env);
		}
		throw err;
	}
	const respBody = {
		ok: true,
		status: "VERIFIED",
		player: {
			player_id: playerId,
			display_name: nickCheck.display_name,
			registered_at: registeredAt,
			last_seen: registeredAt,
			account_status: "active",
		},
		auth: {
			token: rawToken,
			expires_at: expiresAt,
		},
	};
	await saveIdempotency(env, scopeKey, playerId, "/v1/profile/register", 201, respBody);
	return jsonResp(201, respBody, env);
}

async function handleRunStart(request, env, player) {
	const idem = getIdemHeader(request);
	const scopeKey = idem ? `run_start:${player.player_id}:${idem}` : null;
	if (scopeKey) {
		const cached = await readIdempotency(env, scopeKey);
		if (cached) return jsonResp(cached.status, cached.body, env);
	}
	const body = await parseJsonBody(request);
	if (!body.ok) return errorResp(400, "INVALID_JSON", body.message, env);
	const difficulty = String(body.data.difficulty || "medium").toLowerCase();
	if (!VALID_DIFFICULTIES.has(difficulty)) {
		return errorResp(400, "INVALID_DIFFICULTY", "Difficulty must be easy, medium, or hard.", env);
	}
	const rawPlatform = String(body.data.platform || "unknown").toLowerCase();
	const platform = VALID_PLATFORMS.has(rawPlatform) ? rawPlatform : "unknown";
	const gameVersion = String(body.data.game_version || "1.0.0").replace(/[^\w.-]/g, "").slice(0, 24) || "1.0.0";
	const ts = nowIso(env);
	const runId = "run_" + randomHex(12);
	await env.DB.prepare(
		"INSERT INTO campaign_runs (run_id, player_id, game_version, platform, difficulty, start_timestamp, last_heartbeat_at, is_paused, completion_status, verification_status) " +
		"VALUES (?, ?, ?, ?, ?, ?, ?, 0, 'in_progress', 'pending')"
	).bind(runId, player.player_id, gameVersion, platform, difficulty, ts, ts).run();
	const respBody = {
		ok: true,
		run: {
			run_id: runId,
			player_id: player.player_id,
			game_version: gameVersion,
			platform,
			difficulty,
			start_timestamp: ts,
			completion_status: "in_progress",
			verification_status: "pending",
		},
	};
	await saveIdempotency(env, scopeKey, player.player_id, "/v1/runs/start", 201, respBody);
	return jsonResp(201, respBody, env);
}

async function getOwnedRun(env, runId, playerId) {
	if (!runId || typeof runId !== "string") return null;
	return await env.DB.prepare(
		"SELECT * FROM campaign_runs WHERE run_id = ? AND player_id = ?"
	).bind(runId, playerId).first();
}

async function handleRunHeartbeat(request, env, player) {
	const body = await parseJsonBody(request);
	if (!body.ok) return errorResp(400, "INVALID_JSON", body.message, env);
	const run = await getOwnedRun(env, body.data.run_id, player.player_id);
	if (!run) return errorResp(404, "RUN_NOT_FOUND", "Campaign run not found.", env);
	const accrued = await accrueRunActiveTime(env, run, nowMs(env));
	return jsonResp(200, {
		ok: true,
		run_id: run.run_id,
		is_paused: Number(run.is_paused) === 1,
		delta_seconds: accrued.deltaSec,
		server_tracked_seconds: accrued.newRunTracked,
	}, env);
}

async function handleRunPause(request, env, player) {
	const body = await parseJsonBody(request);
	if (!body.ok) return errorResp(400, "INVALID_JSON", body.message, env);
	const run = await getOwnedRun(env, body.data.run_id, player.player_id);
	if (!run) return errorResp(404, "RUN_NOT_FOUND", "Campaign run not found.", env);
	const tMs = nowMs(env);
	const accrued = await accrueRunActiveTime(env, run, tMs);
	const ts = new Date(tMs).toISOString();
	await env.DB.prepare(
		"UPDATE campaign_runs SET is_paused = 1, paused_at = ?, last_heartbeat_at = ? WHERE run_id = ?"
	).bind(ts, ts, run.run_id).run();
	return jsonResp(200, {
		ok: true,
		run_id: run.run_id,
		is_paused: true,
		paused_at: ts,
		server_tracked_seconds: accrued.newRunTracked,
	}, env);
}

async function handleRunResume(request, env, player) {
	const body = await parseJsonBody(request);
	if (!body.ok) return errorResp(400, "INVALID_JSON", body.message, env);
	const run = await getOwnedRun(env, body.data.run_id, player.player_id);
	if (!run) return errorResp(404, "RUN_NOT_FOUND", "Campaign run not found.", env);
	const ts = nowIso(env);
	await env.DB.prepare(
		"UPDATE campaign_runs SET is_paused = 0, paused_at = NULL, last_heartbeat_at = ? WHERE run_id = ?"
	).bind(ts, run.run_id).run();
	await env.DB.prepare(
		"UPDATE level_results SET last_resume_at = ? WHERE run_id = ? AND completion_status = 'in_progress'"
	).bind(ts, run.run_id).run();
	return jsonResp(200, { ok: true, run_id: run.run_id, is_paused: false, resumed_at: ts }, env);
}

async function handleLevelStart(request, env, player) {
	const body = await parseJsonBody(request);
	if (!body.ok) return errorResp(400, "INVALID_JSON", body.message, env);
	const run = await getOwnedRun(env, body.data.run_id, player.player_id);
	if (!run) return errorResp(404, "RUN_NOT_FOUND", "Campaign run not found.", env);
	if (run.completion_status !== "in_progress") {
		return errorResp(409, "RUN_CLOSED", "Cannot start a level in a finished run.", env);
	}
	const levelNum = Math.floor(Number(body.data.level_number));
	if (!Number.isInteger(levelNum) || levelNum < 1 || levelNum > TOTAL_LEVELS) {
		return errorResp(400, "INVALID_LEVEL", "level_number must be between 1 and 16.", env);
	}
	const isOfflineSync = Boolean(body.data.offline_sync);
	if (levelNum > 1 && !isOfflineSync) {
		const prev = await env.DB.prepare(
			"SELECT completion_status FROM level_results WHERE run_id = ? AND level_number = ?"
		).bind(run.run_id, levelNum - 1).first();
		if (!prev || prev.completion_status !== "completed") {
			return errorResp(409, "SEQUENCE_VIOLATION", `Level ${levelNum - 1} must be completed before starting Level ${levelNum}.`, env);
		}
	}
	const ts = nowIso(env);
	const existing = await env.DB.prepare(
		"SELECT * FROM level_results WHERE run_id = ? AND level_number = ?"
	).bind(run.run_id, levelNum).first();
	let resultId;
	let attempts = 1;
	if (existing) {
		resultId = existing.result_id;
		attempts = Number(existing.attempts) + 1;
		const nextRetries = Number(existing.retries) + (body.data.is_retry ? 1 : 0);
		await env.DB.prepare(
			"UPDATE level_results SET attempts = ?, retries = ?, last_resume_at = ? WHERE result_id = ?"
		).bind(attempts, nextRetries, ts, resultId).run();
		if (body.data.is_retry) {
			await env.DB.prepare(
				"UPDATE campaign_runs SET retries = retries + 1, last_heartbeat_at = ? WHERE run_id = ?"
			).bind(ts, run.run_id).run();
		}
	} else {
		resultId = "lvl_" + randomHex(12);
		await env.DB.prepare(
			"INSERT INTO level_results (result_id, run_id, player_id, level_number, start_timestamp, last_resume_at, attempts, completion_status, verification_status) " +
			"VALUES (?, ?, ?, ?, ?, ?, 1, 'in_progress', 'pending')"
		).bind(resultId, run.run_id, player.player_id, levelNum, ts, ts).run();
	}
	const startedCount = await env.DB.prepare(
		"SELECT COUNT(*) AS cnt FROM level_results WHERE run_id = ?"
	).bind(run.run_id).first();
	await env.DB.prepare(
		"UPDATE campaign_runs SET levels_started = ?, is_paused = 0, paused_at = NULL, last_heartbeat_at = ? WHERE run_id = ?"
	).bind(Math.min(TOTAL_LEVELS, Number(startedCount.cnt || 0)), ts, run.run_id).run();

	return jsonResp(200, {
		ok: true,
		level_result: {
			result_id: resultId,
			run_id: run.run_id,
			level_number: levelNum,
			attempts,
			start_timestamp: existing ? existing.start_timestamp : ts,
			completion_status: existing ? existing.completion_status : "in_progress",
		},
	}, env);
}

async function handleLevelComplete(request, env, player) {
	const idem = getIdemHeader(request);
	const scopeKey = idem ? `lvl_done:${player.player_id}:${idem}` : null;
	if (scopeKey) {
		const cached = await readIdempotency(env, scopeKey);
		if (cached) return jsonResp(cached.status, cached.body, env);
	}
	const body = await parseJsonBody(request);
	if (!body.ok) return errorResp(400, "INVALID_JSON", body.message, env);
	const run = await getOwnedRun(env, body.data.run_id, player.player_id);
	if (!run) return errorResp(404, "RUN_NOT_FOUND", "Campaign run not found.", env);
	if (run.completion_status !== "in_progress") {
		return errorResp(409, "RUN_CLOSED", "Campaign run is already finalized.", env);
	}
	const levelNum = Math.floor(Number(body.data.level_number));
	if (!Number.isInteger(levelNum) || levelNum < 1 || levelNum > TOTAL_LEVELS) {
		return errorResp(400, "INVALID_LEVEL", "level_number must be between 1 and 16.", env);
	}
	const lr = await env.DB.prepare(
		"SELECT * FROM level_results WHERE run_id = ? AND level_number = ?"
	).bind(run.run_id, levelNum).first();
	if (!lr) {
		return errorResp(409, "LEVEL_NOT_STARTED", `Level ${levelNum} has not been started in this run.`, env);
	}
	if (lr.completion_status === "completed") {
		return errorResp(409, "DUPLICATE_SUBMISSION", `Level ${levelNum} is already completed for this run.`, env);
	}
	if (levelNum > 1) {
		const prev = await env.DB.prepare(
			"SELECT completion_status FROM level_results WHERE run_id = ? AND level_number = ?"
		).bind(run.run_id, levelNum - 1).first();
		if (!prev || prev.completion_status !== "completed") {
			return errorResp(409, "SEQUENCE_VIOLATION", `Level ${levelNum - 1} must be completed before Level ${levelNum}.`, env);
		}
	}

	const tMs = nowMs(env);
	await accrueRunActiveTime(env, run, tMs);
	const refreshedLr = await env.DB.prepare("SELECT * FROM level_results WHERE result_id = ?").bind(lr.result_id).first();
	const serverElapsed = Number(refreshedLr.server_tracked_seconds || 0);
	const rawClientSec = Number(body.data.active_play_seconds);
	if (!Number.isFinite(rawClientSec) || rawClientSec <= 0 || rawClientSec > MAX_LEVEL_SECONDS) {
		return errorResp(400, "INVALID_DURATION", "active_play_seconds must be a positive realistic duration.", env);
	}

	const deaths = clampNonNegInt(body.data.deaths, 10000);
	const retries = clampNonNegInt(body.data.retries, 10000);
	const shard = body.data.shard_collected ? 1 : 0;
	const minSec = minLevelSeconds(env, levelNum);
	const isOfflineSync = Boolean(body.data.offline_sync);

	// Authoritative time: never allow a client claim shorter than server elapsed minus skew tolerance,
	// and never allow impossible sub-minimum clears into competitive VERIFIED leaderboards.
	const authoritativeSec = isOfflineSync
		? rawClientSec
		: Math.max(rawClientSec, Math.max(0, serverElapsed - CLOCK_SKEW_TOLERANCE_SEC));

	let verificationStatus = "verified";
	let rejectionReason = null;
	if (rawClientSec < minSec) {
		verificationStatus = "unverified";
		rejectionReason = `Duration ${rawClientSec.toFixed(1)}s below minimum ${minSec.toFixed(1)}s`;
	} else if (isOfflineSync) {
		verificationStatus = "offline_synced";
		rejectionReason = "Submitted offline without continuous server session tracking";
	} else if (serverElapsed > 0 && rawClientSec + CLOCK_SKEW_TOLERANCE_SEC < serverElapsed * 0.5) {
		verificationStatus = "unverified";
		rejectionReason = "Client duration diverged sharply below server-tracked interval";
	}

	const ts = new Date(tMs).toISOString();
	await env.DB.prepare(
		"UPDATE level_results SET completion_timestamp = ?, active_play_seconds = ?, deaths = ?, retries = ?, " +
		"shard_collected = ?, completion_status = 'completed', verification_status = ? WHERE result_id = ?"
	).bind(ts, authoritativeSec, deaths, retries, shard, verificationStatus, lr.result_id).run();

	// Recompute campaign aggregates from persisted level_results only.
	const agg = await env.DB.prepare(
		"SELECT COUNT(*) AS comp_cnt, COALESCE(SUM(active_play_seconds), 0) AS total_sec, " +
		"COALESCE(SUM(deaths), 0) AS total_deaths, COALESCE(SUM(retries), 0) AS total_retries, " +
		"COALESCE(SUM(shard_collected), 0) AS total_shards " +
		"FROM level_results WHERE run_id = ? AND completion_status = 'completed'"
	).bind(run.run_id).first();

	await env.DB.prepare(
		"UPDATE campaign_runs SET levels_completed = ?, total_active_seconds = ?, deaths = ?, retries = ?, " +
		"shards = ?, last_heartbeat_at = ? WHERE run_id = ?"
	).bind(
		Number(agg.comp_cnt || 0),
		Number(agg.total_sec || 0),
		Number(agg.total_deaths || 0),
		Number(agg.total_retries || 0),
		Math.min(4, Number(agg.total_shards || 0)),
		ts,
		run.run_id
	).run();

	const respBody = {
		ok: true,
		level_result: {
			result_id: lr.result_id,
			run_id: run.run_id,
			level_number: levelNum,
			active_play_seconds: authoritativeSec,
			server_tracked_seconds: serverElapsed,
			completion_timestamp: ts,
			deaths,
			retries,
			shard_collected: Boolean(shard),
			completion_status: "completed",
			verification_status: verificationStatus,
			note: rejectionReason,
		},
		run_levels_completed: Number(agg.comp_cnt || 0),
	};
	await saveIdempotency(env, scopeKey, player.player_id, "/v1/levels/complete", 200, respBody);
	return jsonResp(200, respBody, env);
}

async function handleRunComplete(request, env, player) {
	const idem = getIdemHeader(request);
	const scopeKey = idem ? `run_done:${player.player_id}:${idem}` : null;
	if (scopeKey) {
		const cached = await readIdempotency(env, scopeKey);
		if (cached) return jsonResp(cached.status, cached.body, env);
	}
	const body = await parseJsonBody(request);
	if (!body.ok) return errorResp(400, "INVALID_JSON", body.message, env);
	const run = await getOwnedRun(env, body.data.run_id, player.player_id);
	if (!run) return errorResp(404, "RUN_NOT_FOUND", "Campaign run not found.", env);
	if (run.completion_status === "completed") {
		return errorResp(409, "DUPLICATE_SUBMISSION", "Campaign run already finalized.", env);
	}
	const lvlsRes = await env.DB.prepare(
		"SELECT level_number, active_play_seconds, deaths, retries, shard_collected, completion_status, verification_status " +
		"FROM level_results WHERE run_id = ? ORDER BY level_number ASC"
	).bind(run.run_id).all();
	const lvls = lvlsRes.results || [];
	const completedNums = new Set();
	let allVerified = true;
	let totalSec = 0;
	let totalDeaths = 0;
	let totalRetries = 0;
	let totalShards = 0;
	for (const lr of lvls) {
		if (lr.completion_status === "completed") {
			completedNums.add(Number(lr.level_number));
			totalSec += Number(lr.active_play_seconds || 0);
			totalDeaths += Number(lr.deaths || 0);
			totalRetries += Number(lr.retries || 0);
			totalShards += Number(lr.shard_collected || 0);
			if (lr.verification_status !== "verified") {
				allVerified = false;
			}
		}
	}
	const missing = [];
	for (let i = 1; i <= TOTAL_LEVELS; i++) {
		if (!completedNums.has(i)) missing.push(i);
	}
	if (missing.length > 0) {
		return errorResp(422, "INCOMPLETE_CAMPAIGN", "All 16 levels (L01-L16) must be completed to finish the campaign.", env, { missing_levels: missing });
	}
	// Never trust client-submitted total time. Total comes strictly from SUM(level_results.active_play_seconds).
	const verificationStatus = allVerified ? "verified" : "unverified";
	const ts = nowIso(env);
	await env.DB.prepare(
		"UPDATE campaign_runs SET completion_timestamp = ?, total_active_seconds = ?, levels_completed = ?, " +
		"deaths = ?, retries = ?, shards = ?, completion_status = 'completed', verification_status = ?, is_paused = 0, last_heartbeat_at = ? " +
		"WHERE run_id = ?"
	).bind(ts, totalSec, TOTAL_LEVELS, totalDeaths, totalRetries, Math.min(4, totalShards), verificationStatus, ts, run.run_id).run();

	let fastestRank = null;
	let firstRank = null;
	if (verificationStatus === "verified") {
		const fRows = await computeFastestRows(env);
		const ffRows = await computeFirstFinisherRows(env);
		const fm = fRows.find((r) => r.player_id === player.player_id);
		const ffm = ffRows.find((r) => r.player_id === player.player_id);
		fastestRank = fm ? Number(fm.rank) : null;
		firstRank = ffm ? Number(ffm.rank) : null;
	}
	const respBody = {
		ok: true,
		run: {
			run_id: run.run_id,
			player_id: player.player_id,
			completion_timestamp: ts,
			total_active_seconds: totalSec,
			levels_completed: TOTAL_LEVELS,
			deaths: totalDeaths,
			retries: totalRetries,
			shards: Math.min(4, totalShards),
			difficulty: run.difficulty,
			completion_status: "completed",
			verification_status: verificationStatus,
			fastest_rank: fastestRank,
			first_finisher_rank: firstRank,
		},
	};
	await saveIdempotency(env, scopeKey, player.player_id, "/v1/runs/complete", 200, respBody);
	return jsonResp(200, respBody, env);
}

async function handleStats(request, env, player) {
	const runsRes = await env.DB.prepare(
		"SELECT * FROM campaign_runs WHERE player_id = ? ORDER BY start_timestamp DESC"
	).bind(player.player_id).all();
	const runs = runsRes.results || [];
	const lvlsRes = await env.DB.prepare(
		"SELECT * FROM level_results WHERE player_id = ?"
	).bind(player.player_id).all();
	const lvls = lvlsRes.results || [];

	const fRows = await computeFastestRows(env);
	const ffRows = await computeFirstFinisherRows(env);
	const myFast = fRows.find((r) => r.player_id === player.player_id);
	const myFirst = ffRows.find((r) => r.player_id === player.player_id);

	const startedSet = new Set();
	const completedSet = new Set();
	const perLevel = [];
	for (let n = 1; n <= TOTAL_LEVELS; n++) {
		const sub = lvls.filter((r) => Number(r.level_number) === n);
		if (sub.length > 0) startedSet.add(n);
		let bestTime = null;
		let totalAttempts = 0;
		let totalDeaths = 0;
		let shardGot = false;
		let bestVerif = "pending";
		let anyDone = false;
		for (const row of sub) {
			totalAttempts += Number(row.attempts || 0);
			totalDeaths += Number(row.deaths || 0);
			if (Number(row.shard_collected) === 1) shardGot = true;
			if (row.completion_status === "completed") {
				anyDone = true;
				completedSet.add(n);
				const t = Number(row.active_play_seconds || 0);
				if (bestTime === null || t < bestTime) {
					bestTime = t;
					bestVerif = row.verification_status;
				}
			}
		}
		perLevel.push({
			level_number: n,
			status: anyDone ? (bestVerif === "verified" ? "VERIFIED" : bestVerif.toUpperCase()) : (sub.length > 0 ? "IN_PROGRESS" : "NOT_STARTED"),
			best_time_seconds: bestTime,
			attempts: totalAttempts,
			deaths: totalDeaths,
			shard_collected: shardGot,
			verification_status: bestVerif,
		});
	}

	const finishedLevels = perLevel.filter((l) => l.best_time_seconds !== null);
	let fastestLevel = null;
	let slowestLevel = null;
	if (finishedLevels.length > 0) {
		const sorted = [...finishedLevels].sort((a, b) => a.best_time_seconds - b.best_time_seconds);
		fastestLevel = { level_number: sorted[0].level_number, seconds: sorted[0].best_time_seconds };
		slowestLevel = { level_number: sorted[sorted.length - 1].level_number, seconds: sorted[sorted.length - 1].best_time_seconds };
	}

	let totalActiveSec = 0;
	let totalDeathsAll = 0;
	let totalRetriesAll = 0;
	let maxShards = 0;
	let latestDifficulty = "medium";
	if (runs.length > 0) latestDifficulty = runs[0].difficulty;
	for (const r of runs) {
		totalActiveSec += Number(r.total_active_seconds || 0);
		totalDeathsAll += Number(r.deaths || 0);
		totalRetriesAll += Number(r.retries || 0);
		maxShards = Math.max(maxShards, Number(r.shards || 0));
	}

	return jsonResp(200, {
		ok: true,
		source: "LIVE",
		stats: {
			player_id: player.player_id,
			display_name: player.display_name,
			global_rank: myFast ? Number(myFast.rank) : null,
			first_finisher_rank: myFirst ? Number(myFirst.rank) : null,
			total_ranked_players: fRows.length,
			levels_started: startedSet.size,
			levels_completed: completedSet.size,
			completion_pct: Math.round((completedSet.size / TOTAL_LEVELS) * 1000) / 10,
			total_active_seconds: totalActiveSec,
			total_deaths: totalDeathsAll,
			total_retries: totalRetriesAll,
			total_sessions: runs.length,
			difficulty: myFast ? myFast.difficulty : latestDifficulty,
			shards_collected: maxShards,
			best_campaign_time: myFast ? Number(myFast.total_active_seconds) : null,
			best_campaign_rank: myFast ? Number(myFast.rank) : null,
			completion_date: myFast ? myFast.completion_timestamp : (myFirst ? myFirst.completion_timestamp : null),
			fastest_level: fastestLevel,
			slowest_level: slowestLevel,
			levels: perLevel,
		},
	}, env);
}

async function optionalPlayerId(request, env) {
	const tok = parseBearer(request);
	if (!tok) return null;
	const th = await sha256Hex(tok);
	const row = await env.DB.prepare("SELECT player_id FROM players WHERE token_hash = ? AND account_status = 'active'").bind(th).first();
	return row ? row.player_id : null;
}

export default {
	async fetch(request, env) {
		const startMs = Date.now();
		const url = new URL(request.url);
		const method = request.method.toUpperCase();
		const path = url.pathname.replace(/\/+$/, "") || "/";
		let resp;

		try {
			if (method === "OPTIONS") {
				return new Response(null, { status: 204, headers: getCorsHeaders(env) });
			}
			if (!env || !env.DB) {
				return errorResp(503, "DB_UNAVAILABLE", "Database binding is not configured.", env);
			}

			// Global per-IP rate limit (except health check).
			if (path !== "/v1/health") {
				const ip = request.headers.get("CF-Connecting-IP") || request.headers.get("X-Forwarded-For") || "local";
				const limit = Number((env && env.RATE_LIMIT_PER_MIN) || 120);
				if (!(await checkRateLimit(env, `ip:${ip}`, limit))) {
					return errorResp(429, "RATE_LIMITED", "Too many requests. Please slow down.", env);
				}
			}

			if (method === "GET" && path === "/v1/health") {
				resp = jsonResp(200, { ok: true, service: "jashu-eclipse-leaderboard", ts: nowIso(env) }, env);
			} else if (method === "POST" && path === "/v1/profile/register") {
				resp = await handleRegister(request, env);
			} else if (method === "GET" && path === "/v1/profile/me") {
				const auth = await authenticatePlayer(request, env);
				resp = auth.ok
					? jsonResp(200, { ok: true, status: "VERIFIED", player: auth.player }, env)
					: errorResp(auth.status, auth.code, auth.message, env);
			} else if (method === "POST" && path === "/v1/runs/start") {
				const auth = await authenticatePlayer(request, env);
				resp = auth.ok ? await handleRunStart(request, env, auth.player) : errorResp(auth.status, auth.code, auth.message, env);
			} else if (method === "POST" && path === "/v1/runs/heartbeat") {
				const auth = await authenticatePlayer(request, env);
				resp = auth.ok ? await handleRunHeartbeat(request, env, auth.player) : errorResp(auth.status, auth.code, auth.message, env);
			} else if (method === "POST" && path === "/v1/runs/pause") {
				const auth = await authenticatePlayer(request, env);
				resp = auth.ok ? await handleRunPause(request, env, auth.player) : errorResp(auth.status, auth.code, auth.message, env);
			} else if (method === "POST" && path === "/v1/runs/resume") {
				const auth = await authenticatePlayer(request, env);
				resp = auth.ok ? await handleRunResume(request, env, auth.player) : errorResp(auth.status, auth.code, auth.message, env);
			} else if (method === "POST" && path === "/v1/levels/start") {
				const auth = await authenticatePlayer(request, env);
				resp = auth.ok ? await handleLevelStart(request, env, auth.player) : errorResp(auth.status, auth.code, auth.message, env);
			} else if (method === "POST" && path === "/v1/levels/complete") {
				const auth = await authenticatePlayer(request, env);
				resp = auth.ok ? await handleLevelComplete(request, env, auth.player) : errorResp(auth.status, auth.code, auth.message, env);
			} else if (method === "POST" && path === "/v1/runs/complete") {
				const auth = await authenticatePlayer(request, env);
				resp = auth.ok ? await handleRunComplete(request, env, auth.player) : errorResp(auth.status, auth.code, auth.message, env);
			} else if (method === "GET" && path === "/v1/leaderboard/global") {
				const { page, limit, search } = parsePagination(url);
				const selfId = await optionalPlayerId(request, env);
				const rows = await computeFastestRows(env);
				resp = jsonResp(200, { ok: true, source: "LIVE", board: "fastest_campaign", ...paginateAndFindSelf(rows, page, limit, search, selfId) }, env);
			} else if (method === "GET" && path === "/v1/leaderboard/first-finishers") {
				const { page, limit, search } = parsePagination(url);
				const selfId = await optionalPlayerId(request, env);
				const rows = await computeFirstFinisherRows(env);
				resp = jsonResp(200, { ok: true, source: "LIVE", board: "first_finishers", ...paginateAndFindSelf(rows, page, limit, search, selfId) }, env);
			} else if (method === "GET" && /^\/v1\/leaderboard\/level\/\d+$/.test(path)) {
				const lvlNum = Number(path.split("/").pop());
				if (lvlNum < 1 || lvlNum > TOTAL_LEVELS) {
					resp = errorResp(400, "INVALID_LEVEL", "Level ID must be 1 to 16.", env);
				} else {
					const { page, limit, search } = parsePagination(url);
					const selfId = await optionalPlayerId(request, env);
					const rows = await computeLevelBoardRows(env, lvlNum);
					resp = jsonResp(200, { ok: true, source: "LIVE", board: `level_${lvlNum}`, level_number: lvlNum, ...paginateAndFindSelf(rows, page, limit, search, selfId) }, env);
				}
			} else if (method === "GET" && path === "/v1/players/me/stats") {
				const auth = await authenticatePlayer(request, env);
				resp = auth.ok ? await handleStats(request, env, auth.player) : errorResp(auth.status, auth.code, auth.message, env);
			} else {
				resp = errorResp(404, "NOT_FOUND", `Route not found: ${method} ${path}`, env);
			}
		} catch (err) {
			console.error(JSON.stringify({ level: "error", method, path, message: String(err && err.message || err) }));
			resp = errorResp(500, "INTERNAL_ERROR", "Internal server error.", env);
		}

		// Log request metadata only — never log tokens, auth headers, or request bodies.
		if (!(env && env.QUIET_LOGS === "1")) {
			console.log(JSON.stringify({ method, path, status: resp.status, ms: Date.now() - startMs }));
		}
		return resp;
	},
};

export { validateNickname };
