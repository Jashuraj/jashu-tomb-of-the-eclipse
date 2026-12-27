// JASHU: Tomb of the Eclipse — Cloudflare Worker + D1 Leaderboard & Compliance API (T-048)
// Zero external dependencies. Web Crypto only (SHA-256 + CSPRNG + constant-time compare).
// Never logs Authorization headers, tokens, refresh/recovery secrets, raw IPs, or request bodies.

const TOTAL_LEVELS = 16;
const MAX_PAGE_LIMIT = 100;
const DEFAULT_PAGE_LIMIT = 25;
const MAX_HEARTBEAT_DELTA_SEC = 120.0;
const MAX_LEVEL_SECONDS = 86400.0;
const DEFAULT_MIN_LEVEL_SECONDS = 25.0;
const CLOCK_SKEW_TOLERANCE_SEC = 15.0;
const DELETE_CONFIRM_TTL_MS = 15 * 60_000;

const VALID_DIFFICULTIES = new Set(["easy", "medium", "hard"]);
const VALID_PLATFORMS = new Set(["windows", "android", "web", "linux", "macos", "ios", "unknown"]);
const VALID_RUN_TYPES = new Set(["campaign", "standalone"]);
const VALID_REPORT_REASONS = new Set(["impersonation", "slur_harassment", "personal_info", "other"]);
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

function nowMs(env) {
	return (env && typeof env.__NOW_MS === "function") ? env.__NOW_MS() : Date.now();
}

function nowIso(env) {
	return new Date(nowMs(env)).toISOString();
}

function getAllowedOrigins(env) {
	const raw = (env && (env.ALLOWED_ORIGINS || env.ALLOWED_ORIGIN)) || "";
	return raw.split(",").map((s) => s.trim()).filter((s) => s && s !== "*");
}

function getCorsHeaders(request, env) {
	const reqOrigin = request ? (request.headers.get("Origin") || "") : "";
	const allowlist = getAllowedOrigins(env);
	const headers = {
		"Vary": "Origin",
		"Access-Control-Allow-Methods": "GET, POST, OPTIONS",
		"Access-Control-Allow-Headers": "Content-Type, Authorization, Idempotency-Key",
		"Access-Control-Max-Age": "86400",
		"X-Content-Type-Options": "nosniff",
		"Cache-Control": "no-store",
	};
	if (reqOrigin && allowlist.includes(reqOrigin)) {
		headers["Access-Control-Allow-Origin"] = reqOrigin;
	} else if (reqOrigin && env && env.ENVIRONMENT === "development" && /^http:\/\/(127\.0\.0\.1|localhost)(:\d+)?$/.test(reqOrigin)) {
		headers["Access-Control-Allow-Origin"] = reqOrigin;
	}
	return headers;
}

function jsonResp(status, body, env, request = null) {
	return new Response(JSON.stringify(body), {
		status,
		headers: {
			"Content-Type": "application/json; charset=utf-8",
			...getCorsHeaders(request, env),
		},
	});
}

function errorResp(status, code, message, env, extra = null, request = null) {
	const payload = { ok: false, error: { code, message } };
	if (extra && typeof extra === "object") {
		payload.error.details = extra;
	}
	return jsonResp(status, payload, env, request);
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

function timingSafeEqualStr(a, b) {
	if (typeof a !== "string" || typeof b !== "string" || a.length !== b.length) return false;
	let diff = 0;
	for (let i = 0; i < a.length; i++) {
		diff |= a.charCodeAt(i) ^ b.charCodeAt(i);
	}
	return diff === 0;
}

async function getClientIpBucket(request, env) {
	const isProd = env && env.ENVIRONMENT === "production";
	// Trust ONLY Cloudflare platform header in production; never trust client X-Forwarded-For.
	const rawIp = isProd
		? (request.headers.get("CF-Connecting-IP") || "unknown_prod")
		: (request.headers.get("CF-Connecting-IP") || request.headers.get("X-Forwarded-For") || "local");
	const day = nowIso(env).slice(0, 10);
	const salt = (env && env.IP_HASH_SALT) ? env.IP_HASH_SALT : "dev_ephemeral_salt";
	const h = await sha256Hex(`${salt}:${day}:${rawIp}`);
	return h.slice(0, 24);
}

function validateNickname(raw) {
	if (typeof raw !== "string") {
		return { ok: false, code: "INVALID_NICKNAME", message: "Nickname must be text." };
	}
	const trimmed = raw.trim();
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
	if (!h.startsWith("Bearer ")) return null;
	const tok = h.slice(7).trim();
	if (tok.length < 16 || tok.length > 256 || !/^[A-Za-z0-9._-]+$/.test(tok)) return null;
	return tok;
}

async function authenticatePlayer(request, env) {
	const token = parseBearer(request);
	if (!token) {
		return { ok: false, status: 401, code: "AUTH_REQUIRED", message: "Authentication token required." };
	}
	const tokenHash = await sha256Hex(token);
	const player = await env.DB.prepare(
		"SELECT player_id, display_name, normalized_name, token_expires_at, registered_at, last_seen, " +
		"account_status, public_leaderboard_opt_in, age_verified_18_plus, terms_version, privacy_notice_version, token_version " +
		"FROM players WHERE token_hash = ?"
	).bind(tokenHash).first();
	if (!player) {
		return { ok: false, status: 401, code: "INVALID_TOKEN", message: "Invalid or revoked authentication token." };
	}
	if (player.account_status !== "active") {
		return { ok: false, status: 403, code: "ACCOUNT_INACTIVE", message: "Account is suspended or inactive." };
	}
	const expMs = Date.parse(player.token_expires_at);
	if (!Number.isFinite(expMs) || expMs <= nowMs(env)) {
		return { ok: false, status: 401, code: "TOKEN_EXPIRED", message: "Session token expired. Refresh or recover your session." };
	}
	const ts = nowIso(env);
	await env.DB.prepare("UPDATE players SET last_seen = ? WHERE player_id = ?").bind(ts, player.player_id).run();
	player.last_seen = ts;
	return { ok: true, player };
}

function authenticateModerator(request, env) {
	const adminTok = (env && env.ADMIN_MODERATION_TOKEN) ? String(env.ADMIN_MODERATION_TOKEN) : "";
	if (!adminTok || adminTok.length < 16) {
		return { ok: false, status: 503, code: "MODERATION_NOT_CONFIGURED", message: "Moderation endpoint is not configured." };
	}
	const supplied = parseBearer(request);
	if (!supplied || !timingSafeEqualStr(supplied, adminTok)) {
		return { ok: false, status: 403, code: "FORBIDDEN", message: "Moderator privileges required." };
	}
	return { ok: true };
}

// Atomic single-statement rate limit UPSERT ... RETURNING (concurrency-safe on D1/SQLite).
async function checkRateLimit(env, bucketKey, maxPerMin) {
	const t = nowMs(env);
	const windowMs = 60_000;
	const row = await env.DB.prepare(
		"INSERT INTO rate_limits (bucket_key, window_start_ms, count) VALUES (?, ?, 1) " +
		"ON CONFLICT(bucket_key) DO UPDATE SET " +
		"window_start_ms = CASE WHEN (? - rate_limits.window_start_ms) >= ? THEN ? ELSE rate_limits.window_start_ms END, " +
		"count = CASE WHEN (? - rate_limits.window_start_ms) >= ? THEN 1 ELSE rate_limits.count + 1 END " +
		"RETURNING count, window_start_ms"
	).bind(bucketKey, t, t, windowMs, t, t, windowMs).first();
	return Boolean(row && Number(row.count) <= maxPerMin);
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
	if (!scopeKey) return null;
	await env.DB.prepare(
		"INSERT OR IGNORE INTO idempotency_keys (scope_key, player_id, endpoint, response_status, response_body, created_at) " +
		"VALUES (?, ?, ?, ?, ?, ?)"
	).bind(scopeKey, playerId || null, endpoint, status, JSON.stringify(bodyObj), nowIso(env)).run();
	// Re-read canonical stored response so concurrent duplicates always observe the same winner.
	return await readIdempotency(env, scopeKey);
}

function getIdemHeader(request) {
	const k = (request.headers.get("Idempotency-Key") || "").trim();
	if (!k || k.length > 128 || !/^[A-Za-z0-9_.:-]+$/.test(k)) return null;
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
	return (levelNum === 1 || levelNum === 2) ? 20.0 : DEFAULT_MIN_LEVEL_SECONDS;
}

function parsePagination(url) {
	const page = Math.max(1, Math.floor(Number(url.searchParams.get("page") || 1)) || 1);
	const rawLimit = Math.floor(Number(url.searchParams.get("limit") || DEFAULT_PAGE_LIMIT)) || DEFAULT_PAGE_LIMIT;
	const limit = Math.max(1, Math.min(MAX_PAGE_LIMIT, rawLimit));
	const search = (url.searchParams.get("search") || "").trim().toLowerCase().slice(0, 16);
	return { page, limit, offset: (page - 1) * limit, search };
}

async function issueSessionTokens(env, playerId, existingFamilyId = null) {
	const tMs = nowMs(env);
	const accessHours = Math.max(1, Math.min(168, Number((env && env.ACCESS_TOKEN_TTL_HOURS) || 24)));
	const refreshDays = Math.max(1, Math.min(365, Number((env && env.REFRESH_TOKEN_TTL_DAYS) || 90)));
	const accessToken = "jsh_" + randomHex(32);
	const refreshToken = "jrf_" + randomHex(32);
	const accessHash = await sha256Hex(accessToken);
	const refreshHash = await sha256Hex(refreshToken);
	const familyId = existingFamilyId || ("fam_" + randomHex(8));
	const accessExpiresAt = new Date(tMs + accessHours * 3600_000).toISOString();
	const refreshExpiresAt = new Date(tMs + refreshDays * 86400_000).toISOString();
	const createdAt = new Date(tMs).toISOString();

	await env.DB.prepare(
		"UPDATE players SET token_hash = ?, token_expires_at = ?, updated_at = ? WHERE player_id = ?"
	).bind(accessHash, accessExpiresAt, createdAt, playerId).run();
	await env.DB.prepare(
		"INSERT INTO refresh_tokens (token_hash, player_id, family_id, expires_at, created_at) VALUES (?, ?, ?, ?, ?)"
	).bind(refreshHash, playerId, familyId, refreshExpiresAt, createdAt).run();
	return {
		token: accessToken,
		expires_at: accessExpiresAt,
		refresh_token: refreshToken,
		refresh_expires_at: refreshExpiresAt,
	};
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

// Public rows strictly enforce public_leaderboard_opt_in = 1 AND omit persistent player_id.
async function computeFastestRows(env) {
	const res = await env.DB.prepare(`
		WITH best_runs AS (
			SELECT
				r.run_id, r.player_id, p.display_name, p.normalized_name,
				r.total_active_seconds, r.completion_timestamp, r.difficulty,
				r.deaths, r.retries, r.shards, r.game_version, r.platform, r.verification_status,
				ROW_NUMBER() OVER (
					PARTITION BY r.player_id
					ORDER BY r.total_active_seconds ASC, r.completion_timestamp ASC, r.deaths ASC, r.retries ASC, r.run_id ASC
				) AS rn
			FROM campaign_runs r
			JOIN players p ON p.player_id = r.player_id
			WHERE r.run_type = 'campaign'
				AND r.completion_status = 'completed'
				AND r.verification_status = 'verified'
				AND r.is_interrupted = 0
				AND r.levels_completed = ?
				AND p.account_status = 'active'
				AND p.public_leaderboard_opt_in = 1
		)
		SELECT
			ROW_NUMBER() OVER (
				ORDER BY total_active_seconds ASC, completion_timestamp ASC, deaths ASC, retries ASC, player_id ASC
			) AS rank,
			player_id, display_name, normalized_name,
			total_active_seconds, completion_timestamp, difficulty,
			deaths, retries, shards, verification_status
		FROM best_runs WHERE rn = 1 ORDER BY rank ASC
	`).bind(TOTAL_LEVELS).all();
	return res.results || [];
}

async function computeFirstFinisherRows(env) {
	const res = await env.DB.prepare(`
		WITH first_runs AS (
			SELECT
				r.run_id, r.player_id, p.display_name, p.normalized_name,
				r.completion_timestamp, r.total_active_seconds, r.difficulty,
				r.deaths, r.retries, r.shards, r.verification_status,
				ROW_NUMBER() OVER (
					PARTITION BY r.player_id
					ORDER BY r.completion_timestamp ASC, r.total_active_seconds ASC, r.run_id ASC
				) AS rn
			FROM campaign_runs r
			JOIN players p ON p.player_id = r.player_id
			WHERE r.run_type = 'campaign'
				AND r.completion_status = 'completed'
				AND r.verification_status = 'verified'
				AND r.is_interrupted = 0
				AND r.levels_completed = ?
				AND r.completion_timestamp IS NOT NULL
				AND p.account_status = 'active'
				AND p.public_leaderboard_opt_in = 1
		)
		SELECT
			ROW_NUMBER() OVER (
				ORDER BY completion_timestamp ASC, total_active_seconds ASC, player_id ASC
			) AS rank,
			player_id, display_name, normalized_name,
			completion_timestamp, total_active_seconds, difficulty,
			deaths, retries, shards, verification_status
		FROM first_runs WHERE rn = 1 ORDER BY rank ASC
	`).bind(TOTAL_LEVELS).all();
	return res.results || [];
}

async function computeLevelBoardRows(env, levelNum) {
	const res = await env.DB.prepare(`
		WITH best_lvl AS (
			SELECT
				lr.result_id, lr.player_id, p.display_name, p.normalized_name,
				lr.level_number, lr.active_play_seconds, lr.completion_timestamp,
				lr.attempts, lr.deaths, lr.retries, lr.shard_collected, lr.verification_status,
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
				AND p.public_leaderboard_opt_in = 1
		)
		SELECT
			ROW_NUMBER() OVER (
				ORDER BY active_play_seconds ASC, completion_timestamp ASC, deaths ASC, retries ASC, player_id ASC
			) AS rank,
			player_id, display_name, normalized_name,
			level_number, active_play_seconds, completion_timestamp,
			attempts, deaths, retries, shard_collected, difficulty, verification_status
		FROM best_lvl WHERE rn = 1 ORDER BY rank ASC
	`).bind(levelNum).all();
	return res.results || [];
}

function toPublicBoardRow(row, selfPlayerId) {
	const isSelf = Boolean(selfPlayerId && row.player_id === selfPlayerId);
	const out = {
		rank: Number(row.rank),
		display_name: row.display_name,
		completion_timestamp: row.completion_timestamp,
		difficulty: row.difficulty,
		deaths: Number(row.deaths || 0),
		retries: Number(row.retries || 0),
		verification_status: row.verification_status,
		is_self: isSelf,
	};
	if (row.total_active_seconds !== undefined) out.total_active_seconds = Number(row.total_active_seconds);
	if (row.active_play_seconds !== undefined) out.active_play_seconds = Number(row.active_play_seconds);
	if (row.shards !== undefined) out.shards = Number(row.shards || 0);
	if (row.level_number !== undefined) out.level_number = Number(row.level_number);
	return out;
}

async function getBlockedNamesSet(env, selfPlayerId) {
	if (!selfPlayerId) return new Set();
	const res = await env.DB.prepare(
		"SELECT blocked_display_name FROM player_blocks WHERE blocker_player_id = ?"
	).bind(selfPlayerId).all();
	const out = new Set();
	for (const r of (res.results || [])) {
		out.add(String(r.blocked_display_name || "").toLowerCase());
	}
	return out;
}

function paginateAndFindSelf(allRows, page, limit, search, selfPlayerId, blockedSet) {
	const visible = blockedSet && blockedSet.size > 0
		? allRows.filter((r) => !blockedSet.has(String(r.normalized_name || "")))
		: allRows;
	const filtered = search
		? visible.filter((r) => String(r.normalized_name || "").includes(search))
		: visible;
	const capped = search ? filtered : filtered.slice(0, MAX_PAGE_LIMIT);
	const offset = (page - 1) * limit;
	const entries = capped.slice(offset, offset + limit).map((r) => toPublicBoardRow(r, selfPlayerId));
	const myRaw = selfPlayerId ? allRows.find((r) => r.player_id === selfPlayerId) : null;
	return {
		entries,
		total: capped.length,
		total_ranked_players: visible.length,
		page,
		limit,
		updated_at: new Date().toISOString(),
		my_entry: myRaw ? toPublicBoardRow(myRaw, selfPlayerId) : null,
	};
}

async function handleRegister(request, env) {
	const ipBucket = await getClientIpBucket(request, env);
	const regLimit = Number((env && env.REGISTER_LIMIT_PER_MIN) || 15);
	if (!(await checkRateLimit(env, `reg:${ipBucket}`, regLimit))) {
		return errorResp(429, "RATE_LIMITED", "Too many registration attempts. Try again shortly.", env, null, request);
	}
	const idem = getIdemHeader(request);
	const scopeKey = idem ? `register:${idem}` : null;
	if (scopeKey) {
		const cached = await readIdempotency(env, scopeKey);
		if (cached) return jsonResp(cached.status, cached.body, env, request);
	}
	const body = await parseJsonBody(request);
	if (!body.ok) return errorResp(400, "INVALID_JSON", body.message, env, null, request);

	// T-048 Age Gate: online profile creation is adults-only (18+) until counsel-approved VPC exists.
	if (body.data.age_verified_18_plus !== true) {
		return errorResp(403, "AGE_INELIGIBLE", "Online profiles require 18+ eligibility under our current policy. Offline play remains available.", env, null, request);
	}
	const termsVer = String(body.data.terms_version || "").trim().slice(0, 32);
	const privVer = String(body.data.privacy_notice_version || "").trim().slice(0, 32);
	if (!termsVer || !privVer) {
		return errorResp(400, "CONSENT_REQUIRED", "Accepted Terms and Privacy Notice versions are required.", env, null, request);
	}
	const nickCheck = validateNickname(body.data.nickname ?? body.data.display_name);
	if (!nickCheck.ok) return errorResp(400, nickCheck.code, nickCheck.message, env, null, request);

	const publicOptIn = body.data.public_leaderboard_opt_in === true ? 1 : 0;
	const docHash = String(body.data.doc_hash || "").slice(0, 80) || (await sha256Hex(`${termsVer}:${privVer}`));
	const locale = String(body.data.locale || "en").slice(0, 16);
	const appVersion = String(body.data.app_version || "1.0.0").slice(0, 24);
	const rawPlatform = String(body.data.platform || "unknown").toLowerCase();
	const platform = VALID_PLATFORMS.has(rawPlatform) ? rawPlatform : "unknown";

	const playerId = "plr_" + randomHex(12);
	const rawAccess = "jsh_" + randomHex(32);
	const rawRefresh = "jrf_" + randomHex(32);
	const rawRecovery = "jrec_" + randomHex(12).toUpperCase();
	const accessHash = await sha256Hex(rawAccess);
	const refreshHash = await sha256Hex(rawRefresh);
	const recoveryHash = await sha256Hex(rawRecovery);
	const familyId = "fam_" + randomHex(8);

	const tMs = nowMs(env);
	const accessHours = Math.max(1, Math.min(168, Number((env && env.ACCESS_TOKEN_TTL_HOURS) || 24)));
	const refreshDays = Math.max(1, Math.min(365, Number((env && env.REFRESH_TOKEN_TTL_DAYS) || 90)));
	const registeredAt = new Date(tMs).toISOString();
	const accessExpiresAt = new Date(tMs + accessHours * 3600_000).toISOString();
	const refreshExpiresAt = new Date(tMs + refreshDays * 86400_000).toISOString();

	try {
		await env.DB.prepare(
			"INSERT INTO players (player_id, display_name, normalized_name, token_hash, token_expires_at, registered_at, last_seen, " +
			"account_status, public_leaderboard_opt_in, age_verified_18_plus, terms_version, privacy_notice_version, recovery_hash, token_version, updated_at) " +
			"VALUES (?, ?, ?, ?, ?, ?, ?, 'active', ?, 1, ?, ?, ?, 1, ?)"
		).bind(
			playerId, nickCheck.display_name, nickCheck.normalized_name, accessHash, accessExpiresAt,
			registeredAt, registeredAt, publicOptIn, termsVer, privVer, recoveryHash, registeredAt
		).run();
	} catch (err) {
		const msg = String(err && err.message || "");
		if (msg.includes("UNIQUE") || msg.includes("constraint")) {
			if (scopeKey) {
				const winner = await readIdempotency(env, scopeKey);
				if (winner) return jsonResp(winner.status, winner.body, env, request);
			}
			return errorResp(409, "NICKNAME_TAKEN", "That explorer name is already taken.", env, null, request);
		}
		throw err;
	}

	await env.DB.prepare(
		"INSERT INTO refresh_tokens (token_hash, player_id, family_id, expires_at, created_at) VALUES (?, ?, ?, ?, ?)"
	).bind(refreshHash, playerId, familyId, refreshExpiresAt, registeredAt).run();

	await env.DB.prepare(
		"INSERT INTO consent_records (consent_id, player_id, terms_version, privacy_notice_version, doc_hash, public_leaderboard_consent, age_eligibility, locale, app_version, platform, source_screen, consented_at, status) " +
		"VALUES (?, ?, ?, ?, ?, ?, '18_plus', ?, ?, ?, 'registration', ?, 'active')"
	).bind("cns_" + randomHex(10), playerId, termsVer, privVer, docHash, publicOptIn, locale, appVersion, platform, registeredAt).run();

	const respBody = {
		ok: true,
		status: "VERIFIED",
		player: {
			player_id: playerId,
			display_name: nickCheck.display_name,
			registered_at: registeredAt,
			last_seen: registeredAt,
			account_status: "active",
			public_leaderboard_opt_in: Boolean(publicOptIn),
			terms_version: termsVer,
			privacy_notice_version: privVer,
		},
		auth: {
			token: rawAccess,
			expires_at: accessExpiresAt,
			refresh_token: rawRefresh,
			refresh_expires_at: refreshExpiresAt,
			recovery_code: rawRecovery,
		},
	};
	const stored = await saveIdempotency(env, scopeKey, playerId, "/v1/profile/register", 201, respBody);
	const out = stored || { status: 201, body: respBody };
	return jsonResp(out.status, out.body, env, request);
}

async function handleRefresh(request, env) {
	const body = await parseJsonBody(request);
	if (!body.ok) return errorResp(400, "INVALID_JSON", body.message, env, null, request);
	const rt = String(body.data.refresh_token || "").trim();
	if (!rt || rt.length < 16) {
		return errorResp(400, "INVALID_REFRESH_TOKEN", "Valid refresh token required.", env, null, request);
	}
	const rHash = await sha256Hex(rt);
	const row = await env.DB.prepare("SELECT * FROM refresh_tokens WHERE token_hash = ?").bind(rHash).first();
	if (!row) {
		return errorResp(401, "INVALID_REFRESH_TOKEN", "Refresh token not recognized.", env, null, request);
	}
	const ts = nowIso(env);
	// Replay protection: reusing an already-rotated token revokes the entire token family!
	if (row.used_at || row.revoked_at) {
		await env.DB.prepare("UPDATE refresh_tokens SET revoked_at = ? WHERE family_id = ?").bind(ts, row.family_id).run();
		await env.DB.prepare("UPDATE players SET token_version = token_version + 1, token_hash = ? WHERE player_id = ?")
			.bind("revoked_" + randomHex(16), row.player_id).run();
		return errorResp(401, "REFRESH_REPLAY_DETECTED", "Refresh token replay detected. All sessions revoked.", env, null, request);
	}
	if (Date.parse(row.expires_at) <= nowMs(env)) {
		return errorResp(401, "REFRESH_EXPIRED", "Refresh token expired. Use your recovery code.", env, null, request);
	}
	const player = await env.DB.prepare("SELECT account_status FROM players WHERE player_id = ?").bind(row.player_id).first();
	if (!player || player.account_status !== "active") {
		return errorResp(403, "ACCOUNT_INACTIVE", "Account is not active.", env, null, request);
	}
	await env.DB.prepare("UPDATE refresh_tokens SET used_at = ? WHERE token_hash = ?").bind(ts, rHash).run();
	const tokens = await issueSessionTokens(env, row.player_id, row.family_id);
	return jsonResp(200, { ok: true, auth: tokens }, env, request);
}

async function handleRecover(request, env) {
	const ipBucket = await getClientIpBucket(request, env);
	if (!(await checkRateLimit(env, `recover:${ipBucket}`, 10))) {
		return errorResp(429, "RATE_LIMITED", "Too many recovery attempts.", env, null, request);
	}
	const body = await parseJsonBody(request);
	if (!body.ok) return errorResp(400, "INVALID_JSON", body.message, env, null, request);
	const nick = String(body.data.nickname || "").trim().toLowerCase();
	const code = String(body.data.recovery_code || "").trim();
	if (!nick || !code) return errorResp(400, "MISSING_FIELDS", "Nickname and recovery code required.", env, null, request);
	const recHash = await sha256Hex(code);
	const player = await env.DB.prepare(
		"SELECT player_id, display_name, recovery_hash, account_status FROM players WHERE normalized_name = ?"
	).bind(nick).first();
	if (!player || !player.recovery_hash || !timingSafeEqualStr(player.recovery_hash, recHash)) {
		return errorResp(401, "INVALID_RECOVERY", "Nickname or recovery code did not match.", env, null, request);
	}
	if (player.account_status !== "active") {
		return errorResp(403, "ACCOUNT_INACTIVE", "Account is not active.", env, null, request);
	}
	const ts = nowIso(env);
	// Revoke all previous refresh tokens and rotate recovery code (one-time use!).
	await env.DB.prepare("UPDATE refresh_tokens SET revoked_at = ? WHERE player_id = ?").bind(ts, player.player_id).run();
	const newRecovery = "jrec_" + randomHex(12).toUpperCase();
	const newRecHash = await sha256Hex(newRecovery);
	await env.DB.prepare("UPDATE players SET recovery_hash = ?, token_version = token_version + 1, updated_at = ? WHERE player_id = ?")
		.bind(newRecHash, ts, player.player_id).run();
	const tokens = await issueSessionTokens(env, player.player_id);
	return jsonResp(200, {
		ok: true,
		player: { player_id: player.player_id, display_name: player.display_name },
		auth: { ...tokens, recovery_code: newRecovery },
	}, env, request);
}

async function handleRevokeAll(env, player, request) {
	const ts = nowIso(env);
	await env.DB.prepare("UPDATE refresh_tokens SET revoked_at = ? WHERE player_id = ?").bind(ts, player.player_id).run();
	await env.DB.prepare("UPDATE players SET token_hash = ?, token_version = token_version + 1, updated_at = ? WHERE player_id = ?")
		.bind("revoked_" + randomHex(16), ts, player.player_id).run();
	return jsonResp(200, { ok: true, revoked: true }, env, request);
}

async function handleConsentUpdate(request, env, player) {
	const body = await parseJsonBody(request);
	if (!body.ok) return errorResp(400, "INVALID_JSON", body.message, env, null, request);
	const termsVer = String(body.data.terms_version || "").trim().slice(0, 32);
	const privVer = String(body.data.privacy_notice_version || "").trim().slice(0, 32);
	if (!termsVer || !privVer) {
		return errorResp(400, "CONSENT_REQUIRED", "Terms and Privacy Notice versions required.", env, null, request);
	}
	const docHash = String(body.data.doc_hash || "").slice(0, 80) || (await sha256Hex(`${termsVer}:${privVer}`));
	const pubOptIn = body.data.public_leaderboard_consent === true ? 1 : 0;
	const locale = String(body.data.locale || "en").slice(0, 16);
	const appVersion = String(body.data.app_version || "1.0.0").slice(0, 24);
	const platform = VALID_PLATFORMS.has(String(body.data.platform || "").toLowerCase()) ? String(body.data.platform).toLowerCase() : "unknown";
	const sourceScreen = String(body.data.source_screen || "privacy_settings").slice(0, 40);
	const ts = nowIso(env);

	await env.DB.prepare(
		"UPDATE players SET terms_version = ?, privacy_notice_version = ?, public_leaderboard_opt_in = ?, updated_at = ? WHERE player_id = ?"
	).bind(termsVer, privVer, pubOptIn, ts, player.player_id).run();
	const consentId = "cns_" + randomHex(10);
	await env.DB.prepare(
		"INSERT INTO consent_records (consent_id, player_id, terms_version, privacy_notice_version, doc_hash, public_leaderboard_consent, age_eligibility, locale, app_version, platform, source_screen, consented_at, status) " +
		"VALUES (?, ?, ?, ?, ?, ?, '18_plus', ?, ?, ?, ?, ?, 'active')"
	).bind(consentId, player.player_id, termsVer, privVer, docHash, pubOptIn, locale, appVersion, platform, sourceScreen, ts).run();
	return jsonResp(200, {
		ok: true,
		consent: {
			consent_id: consentId,
			terms_version: termsVer,
			privacy_notice_version: privVer,
			public_leaderboard_consent: Boolean(pubOptIn),
			consented_at: ts,
			status: "active",
		},
	}, env, request);
}

async function handleConsentWithdraw(env, player, request) {
	const ts = nowIso(env);
	await env.DB.prepare("UPDATE players SET public_leaderboard_opt_in = 0, updated_at = ? WHERE player_id = ?").bind(ts, player.player_id).run();
	await env.DB.prepare(
		"UPDATE consent_records SET withdrawn_at = ?, status = 'withdrawn' WHERE player_id = ? AND status = 'active'"
	).bind(ts, player.player_id).run();
	return jsonResp(200, { ok: true, public_leaderboard_opt_in: false, withdrawn_at: ts, status: "withdrawn" }, env, request);
}

async function handleLeaderboardOptOut(env, player, request) {
	const ts = nowIso(env);
	await env.DB.prepare("UPDATE players SET public_leaderboard_opt_in = 0, updated_at = ? WHERE player_id = ?").bind(ts, player.player_id).run();
	return jsonResp(200, { ok: true, public_leaderboard_opt_in: false, updated_at: ts }, env, request);
}

async function handleProfileCorrection(request, env, player) {
	const body = await parseJsonBody(request);
	if (!body.ok) return errorResp(400, "INVALID_JSON", body.message, env, null, request);
	const nickCheck = validateNickname(body.data.new_nickname ?? body.data.display_name);
	if (!nickCheck.ok) return errorResp(400, nickCheck.code, nickCheck.message, env, null, request);
	const taken = await env.DB.prepare(
		"SELECT player_id FROM players WHERE normalized_name = ? AND player_id != ?"
	).bind(nickCheck.normalized_name, player.player_id).first();
	if (taken) return errorResp(409, "NICKNAME_TAKEN", "That explorer name is already taken.", env, null, request);
	const ts = nowIso(env);
	await env.DB.prepare(
		"UPDATE players SET display_name = ?, normalized_name = ?, updated_at = ? WHERE player_id = ?"
	).bind(nickCheck.display_name, nickCheck.normalized_name, ts, player.player_id).run();
	return jsonResp(200, { ok: true, display_name: nickCheck.display_name, updated_at: ts }, env, request);
}

async function handleExport(env, player, request) {
	const runs = (await env.DB.prepare("SELECT run_id, run_type, game_version, platform, difficulty, start_timestamp, completion_timestamp, total_active_seconds, levels_started, levels_completed, deaths, retries, shards, is_interrupted, completion_status, verification_status FROM campaign_runs WHERE player_id = ? ORDER BY start_timestamp DESC").bind(player.player_id).all()).results || [];
	const levels = (await env.DB.prepare("SELECT result_id, run_id, level_number, start_timestamp, completion_timestamp, active_play_seconds, attempts, deaths, retries, shard_collected, completion_status, verification_status FROM level_results WHERE player_id = ? ORDER BY level_number ASC").bind(player.player_id).all()).results || [];
	const consents = (await env.DB.prepare("SELECT consent_id, terms_version, privacy_notice_version, doc_hash, public_leaderboard_consent, age_eligibility, locale, app_version, platform, source_screen, consented_at, withdrawn_at, status FROM consent_records WHERE player_id = ? ORDER BY consented_at DESC").bind(player.player_id).all()).results || [];
	const blocks = (await env.DB.prepare("SELECT blocked_display_name, created_at FROM player_blocks WHERE blocker_player_id = ?").bind(player.player_id).all()).results || [];
	const delReqs = (await env.DB.prepare("SELECT request_id, source, status, requested_at, completed_at FROM deletion_requests WHERE player_ref = ? ORDER BY requested_at DESC").bind(player.player_id).all()).results || [];
	return jsonResp(200, {
		ok: true,
		exported_at: nowIso(env),
		profile: {
			player_id: player.player_id,
			display_name: player.display_name,
			registered_at: player.registered_at,
			last_seen: player.last_seen,
			account_status: player.account_status,
			public_leaderboard_opt_in: Boolean(player.public_leaderboard_opt_in),
			terms_version: player.terms_version,
			privacy_notice_version: player.privacy_notice_version,
		},
		consent_records: consents,
		campaign_runs: runs,
		level_results: levels,
		blocked_nicknames: blocks,
		deletion_requests: delReqs,
	}, env, request);
}

async function performHardAccountDelete(env, playerId, source, reason, requestId = null) {
	const ts = nowIso(env);
	const anonRef = "del_" + (await sha256Hex(playerId + ":" + ts)).slice(0, 16);
	await env.DB.prepare("DELETE FROM refresh_tokens WHERE player_id = ?").bind(playerId).run();
	await env.DB.prepare("DELETE FROM player_blocks WHERE blocker_player_id = ?").bind(playerId).run();
	await env.DB.prepare("DELETE FROM level_results WHERE player_id = ?").bind(playerId).run();
	await env.DB.prepare("DELETE FROM campaign_runs WHERE player_id = ?").bind(playerId).run();
	await env.DB.prepare("DELETE FROM consent_records WHERE player_id = ?").bind(playerId).run();
	await env.DB.prepare("DELETE FROM idempotency_keys WHERE player_id = ?").bind(playerId).run();
	await env.DB.prepare("UPDATE moderation_reports SET reporter_player_id = NULL WHERE reporter_player_id = ?").bind(playerId).run();
	await env.DB.prepare("DELETE FROM players WHERE player_id = ?").bind(playerId).run();
	if (requestId) {
		await env.DB.prepare(
			"UPDATE deletion_requests SET player_ref = ?, confirm_token_hash = NULL, status = 'completed', completed_at = ?, reason = ? WHERE request_id = ?"
		).bind(anonRef, ts, String(reason || "user_requested").slice(0, 120), requestId).run();
	} else {
		await env.DB.prepare(
			"INSERT INTO deletion_requests (request_id, player_ref, source, status, requested_at, expires_at, completed_at, reason) VALUES (?, ?, ?, 'completed', ?, ?, ?, ?)"
		).bind("delreq_" + randomHex(10), anonRef, source, ts, ts, ts, String(reason || "external_web").slice(0, 120)).run();
	}
	return { completed_at: ts, deletion_ref: anonRef };
}

async function handleDeleteRequest(request, env, player) {
	const body = await parseJsonBody(request);
	if (!body.ok) return errorResp(400, "INVALID_JSON", body.message, env, null, request);
	const tMs = nowMs(env);
	const reqId = "delreq_" + randomHex(10);
	const confirmTok = "jdel_" + randomHex(16);
	const confirmHash = await sha256Hex(confirmTok);
	const reqAt = new Date(tMs).toISOString();
	const expAt = new Date(tMs + DELETE_CONFIRM_TTL_MS).toISOString();
	await env.DB.prepare(
		"INSERT INTO deletion_requests (request_id, player_ref, confirm_token_hash, source, status, requested_at, expires_at, reason) " +
		"VALUES (?, ?, ?, 'in_app', 'pending', ?, ?, ?)"
	).bind(reqId, player.player_id, confirmHash, reqAt, expAt, String(body.data.reason || "user_requested").slice(0, 120)).run();
	return jsonResp(200, {
		ok: true,
		request_id: reqId,
		confirm_token: confirmTok,
		expires_at: expAt,
		note: "Deletion immediately revokes tokens, removes public leaderboard entries, and deletes profile/run data.",
	}, env, request);
}

async function handleDeleteConfirm(request, env, player) {
	const body = await parseJsonBody(request);
	if (!body.ok) return errorResp(400, "INVALID_JSON", body.message, env, null, request);
	const reqId = String(body.data.request_id || "").trim();
	const confirmTok = String(body.data.confirm_token || "").trim();
	if (!reqId || !confirmTok) {
		return errorResp(400, "CONFIRM_REQUIRED", "request_id and confirm_token are required.", env, null, request);
	}
	const row = await env.DB.prepare(
		"SELECT * FROM deletion_requests WHERE request_id = ? AND player_ref = ? AND status = 'pending'"
	).bind(reqId, player.player_id).first();
	if (!row) return errorResp(404, "REQUEST_NOT_FOUND", "Pending deletion request not found.", env, null, request);
	if (Date.parse(row.expires_at) <= nowMs(env)) {
		return errorResp(410, "CONFIRM_EXPIRED", "Deletion confirmation expired. Request a new one.", env, null, request);
	}
	const suppliedHash = await sha256Hex(confirmTok);
	if (!row.confirm_token_hash || !timingSafeEqualStr(row.confirm_token_hash, suppliedHash)) {
		return errorResp(403, "INVALID_CONFIRM_TOKEN", "Confirmation token did not match.", env, null, request);
	}
	const res = await performHardAccountDelete(env, player.player_id, "in_app", row.reason, reqId);
	return jsonResp(200, { ok: true, deleted: true, ...res }, env, request);
}

// External web deletion path usable AFTER app uninstall using nickname + one-time recovery code.
async function handleExternalDelete(request, env) {
	const ipBucket = await getClientIpBucket(request, env);
	if (!(await checkRateLimit(env, `extdel:${ipBucket}`, 10))) {
		return errorResp(429, "RATE_LIMITED", "Too many deletion requests.", env, null, request);
	}
	const body = await parseJsonBody(request);
	if (!body.ok) return errorResp(400, "INVALID_JSON", body.message, env, null, request);
	const nick = String(body.data.nickname || "").trim().toLowerCase();
	const code = String(body.data.recovery_code || "").trim();
	if (!nick || !code) return errorResp(400, "MISSING_FIELDS", "Nickname and recovery code are required.", env, null, request);
	const recHash = await sha256Hex(code);
	const player = await env.DB.prepare("SELECT player_id, recovery_hash FROM players WHERE normalized_name = ?").bind(nick).first();
	if (!player || !player.recovery_hash || !timingSafeEqualStr(player.recovery_hash, recHash)) {
		return errorResp(401, "INVALID_RECOVERY", "Nickname or recovery code did not match.", env, null, request);
	}
	const res = await performHardAccountDelete(env, player.player_id, "external_web", "external_web_uninstall");
	return jsonResp(200, { ok: true, deleted: true, ...res }, env, request);
}

async function handleModerationReport(request, env, player) {
	const repLimit = Number((env && env.REPORT_LIMIT_PER_MIN) || 10);
	if (!(await checkRateLimit(env, `rep:${player.player_id}`, repLimit))) {
		return errorResp(429, "RATE_LIMITED", "Too many reports submitted. Please wait.", env, null, request);
	}
	const body = await parseJsonBody(request);
	if (!body.ok) return errorResp(400, "INVALID_JSON", body.message, env, null, request);
	const targetName = String(body.data.target_display_name || "").trim().slice(0, 16);
	const reason = String(body.data.reason || "other").toLowerCase();
	const note = String(body.data.note || "").trim().slice(0, 300);
	if (!targetName) return errorResp(400, "TARGET_REQUIRED", "target_display_name is required.", env, null, request);
	if (!VALID_REPORT_REASONS.has(reason)) {
		return errorResp(400, "INVALID_REASON", "Reason must be impersonation, slur_harassment, personal_info, or other.", env, null, request);
	}
	const targetRow = await env.DB.prepare("SELECT player_id FROM players WHERE normalized_name = ?").bind(targetName.toLowerCase()).first();
	const repId = "rpt_" + randomHex(10);
	const ts = nowIso(env);
	await env.DB.prepare(
		"INSERT INTO moderation_reports (report_id, reporter_player_id, target_display_name, target_player_id, reason, note, status, created_at) " +
		"VALUES (?, ?, ?, ?, ?, ?, 'open', ?)"
	).bind(repId, player.player_id, targetName, targetRow ? targetRow.player_id : null, reason, note, ts).run();
	return jsonResp(201, { ok: true, report_id: repId, status: "open", created_at: ts }, env, request);
}

async function handleModerationBlock(request, env, player) {
	const body = await parseJsonBody(request);
	if (!body.ok) return errorResp(400, "INVALID_JSON", body.message, env, null, request);
	const name = String(body.data.blocked_display_name || "").trim().slice(0, 16);
	if (!name) return errorResp(400, "TARGET_REQUIRED", "blocked_display_name required.", env, null, request);
	const unblock = Boolean(body.data.unblock);
	if (unblock) {
		await env.DB.prepare("DELETE FROM player_blocks WHERE blocker_player_id = ? AND blocked_display_name = ?")
			.bind(player.player_id, name).run();
		return jsonResp(200, { ok: true, blocked: false, blocked_display_name: name }, env, request);
	}
	await env.DB.prepare(
		"INSERT OR IGNORE INTO player_blocks (blocker_player_id, blocked_display_name, created_at) VALUES (?, ?, ?)"
	).bind(player.player_id, name, nowIso(env)).run();
	return jsonResp(200, { ok: true, blocked: true, blocked_display_name: name }, env, request);
}

async function handleModerationQueue(env, request) {
	const res = await env.DB.prepare(
		"SELECT report_id, target_display_name, reason, note, status, moderator_action, created_at, reviewed_at FROM moderation_reports ORDER BY created_at DESC LIMIT 100"
	).all();
	return jsonResp(200, { ok: true, reports: res.results || [] }, env, request);
}

async function handleModerationAction(request, env) {
	const body = await parseJsonBody(request);
	if (!body.ok) return errorResp(400, "INVALID_JSON", body.message, env, null, request);
	const reportId = String(body.data.report_id || "").trim();
	const action = String(body.data.action || "").toLowerCase(); // dismiss | suspend | reinstate | rename
	const ts = nowIso(env);
	const rep = await env.DB.prepare("SELECT * FROM moderation_reports WHERE report_id = ?").bind(reportId).first();
	if (!rep) return errorResp(404, "REPORT_NOT_FOUND", "Report not found.", env, null, request);
	if (action === "suspend" && rep.target_player_id) {
		await env.DB.prepare("UPDATE players SET account_status = 'suspended', suspended_reason = ?, updated_at = ? WHERE player_id = ?")
			.bind(String(body.data.note || "policy_violation").slice(0, 120), ts, rep.target_player_id).run();
	} else if (action === "reinstate" && rep.target_player_id) {
		await env.DB.prepare("UPDATE players SET account_status = 'active', suspended_reason = NULL, updated_at = ? WHERE player_id = ?")
			.bind(ts, rep.target_player_id).run();
	} else if (action === "rename" && rep.target_player_id) {
		const check = validateNickname(body.data.new_nickname);
		if (!check.ok) return errorResp(400, check.code, check.message, env, null, request);
		await env.DB.prepare("UPDATE players SET display_name = ?, normalized_name = ?, updated_at = ? WHERE player_id = ?")
			.bind(check.display_name, check.normalized_name, ts, rep.target_player_id).run();
	}
	await env.DB.prepare(
		"UPDATE moderation_reports SET status = ?, moderator_action = ?, reviewed_at = ? WHERE report_id = ?"
	).bind(action === "dismiss" ? "dismissed" : "actioned", action, ts, reportId).run();
	return jsonResp(200, { ok: true, report_id: reportId, action, reviewed_at: ts }, env, request);
}

async function handleRunStart(request, env, player) {
	if (!player.age_verified_18_plus) {
		return errorResp(403, "AGE_INELIGIBLE", "Online runs require 18+ eligibility.", env, null, request);
	}
	const idem = getIdemHeader(request);
	const scopeKey = idem ? `run_start:${player.player_id}:${idem}` : null;
	if (scopeKey) {
		const cached = await readIdempotency(env, scopeKey);
		if (cached) return jsonResp(cached.status, cached.body, env, request);
	}
	const body = await parseJsonBody(request);
	if (!body.ok) return errorResp(400, "INVALID_JSON", body.message, env, null, request);
	const difficulty = String(body.data.difficulty || "medium").toLowerCase();
	if (!VALID_DIFFICULTIES.has(difficulty)) return errorResp(400, "INVALID_DIFFICULTY", "Difficulty must be easy, medium, or hard.", env, null, request);
	const rawType = String(body.data.run_type || "campaign").toLowerCase();
	const runType = VALID_RUN_TYPES.has(rawType) ? rawType : "campaign";
	const rawPlatform = String(body.data.platform || "unknown").toLowerCase();
	const platform = VALID_PLATFORMS.has(rawPlatform) ? rawPlatform : "unknown";
	const gameVersion = String(body.data.game_version || "1.0.0").replace(/[^\w.-]/g, "").slice(0, 24) || "1.0.0";
	const ts = nowIso(env);
	const runId = "run_" + randomHex(12);
	await env.DB.prepare(
		"INSERT INTO campaign_runs (run_id, player_id, run_type, game_version, platform, difficulty, start_timestamp, last_heartbeat_at, is_paused, is_interrupted, completion_status, verification_status) " +
		"VALUES (?, ?, ?, ?, ?, ?, ?, ?, 0, 0, 'in_progress', 'pending')"
	).bind(runId, player.player_id, runType, gameVersion, platform, difficulty, ts, ts).run();
	const respBody = {
		ok: true,
		run: {
			run_id: runId, run_type: runType, game_version: gameVersion,
			platform, difficulty, start_timestamp: ts,
			completion_status: "in_progress", verification_status: "pending",
		},
	};
	const stored = await saveIdempotency(env, scopeKey, player.player_id, "/v1/runs/start", 201, respBody);
	const out = stored || { status: 201, body: respBody };
	return jsonResp(out.status, out.body, env, request);
}

async function getOwnedRun(env, runId, playerId) {
	if (!runId || typeof runId !== "string") return null;
	return await env.DB.prepare("SELECT * FROM campaign_runs WHERE run_id = ? AND player_id = ?").bind(runId, playerId).first();
}

async function handleRunHeartbeat(request, env, player) {
	const body = await parseJsonBody(request);
	if (!body.ok) return errorResp(400, "INVALID_JSON", body.message, env, null, request);
	const run = await getOwnedRun(env, body.data.run_id, player.player_id);
	if (!run) return errorResp(404, "RUN_NOT_FOUND", "Campaign run not found.", env, null, request);
	const accrued = await accrueRunActiveTime(env, run, nowMs(env));
	return jsonResp(200, { ok: true, run_id: run.run_id, is_paused: Number(run.is_paused) === 1, delta_seconds: accrued.deltaSec, server_tracked_seconds: accrued.newRunTracked }, env, request);
}

async function handleRunPause(request, env, player) {
	const body = await parseJsonBody(request);
	if (!body.ok) return errorResp(400, "INVALID_JSON", body.message, env, null, request);
	const run = await getOwnedRun(env, body.data.run_id, player.player_id);
	if (!run) return errorResp(404, "RUN_NOT_FOUND", "Campaign run not found.", env, null, request);
	const tMs = nowMs(env);
	const accrued = await accrueRunActiveTime(env, run, tMs);
	const ts = new Date(tMs).toISOString();
	await env.DB.prepare("UPDATE campaign_runs SET is_paused = 1, paused_at = ?, last_heartbeat_at = ? WHERE run_id = ?").bind(ts, ts, run.run_id).run();
	return jsonResp(200, { ok: true, run_id: run.run_id, is_paused: true, paused_at: ts, server_tracked_seconds: accrued.newRunTracked }, env, request);
}

async function handleRunResume(request, env, player) {
	const body = await parseJsonBody(request);
	if (!body.ok) return errorResp(400, "INVALID_JSON", body.message, env, null, request);
	const run = await getOwnedRun(env, body.data.run_id, player.player_id);
	if (!run) return errorResp(404, "RUN_NOT_FOUND", "Campaign run not found.", env, null, request);
	const ts = nowIso(env);
	await env.DB.prepare("UPDATE campaign_runs SET is_paused = 0, paused_at = NULL, last_heartbeat_at = ? WHERE run_id = ?").bind(ts, run.run_id).run();
	await env.DB.prepare("UPDATE level_results SET last_resume_at = ? WHERE run_id = ? AND completion_status = 'in_progress'").bind(ts, run.run_id).run();
	return jsonResp(200, { ok: true, run_id: run.run_id, is_paused: false, resumed_at: ts }, env, request);
}

async function handleLevelStart(request, env, player) {
	const body = await parseJsonBody(request);
	if (!body.ok) return errorResp(400, "INVALID_JSON", body.message, env, null, request);
	const run = await getOwnedRun(env, body.data.run_id, player.player_id);
	if (!run) return errorResp(404, "RUN_NOT_FOUND", "Campaign run not found.", env, null, request);
	if (run.completion_status !== "in_progress") return errorResp(409, "RUN_CLOSED", "Cannot start a level in a finished run.", env, null, request);
	const levelNum = Math.floor(Number(body.data.level_number));
	if (!Number.isInteger(levelNum) || levelNum < 1 || levelNum > TOTAL_LEVELS) return errorResp(400, "INVALID_LEVEL", "level_number must be 1 to 16.", env, null, request);
	const isOfflineSync = Boolean(body.data.offline_sync) || Boolean(body.data.is_interrupted);
	// Only campaign runs enforce strict L01-L16 sequence; standalone Chapter Select runs validate individually.
	if (run.run_type === "campaign" && levelNum > 1 && !isOfflineSync) {
		const prev = await env.DB.prepare("SELECT completion_status FROM level_results WHERE run_id = ? AND level_number = ?").bind(run.run_id, levelNum - 1).first();
		if (!prev || prev.completion_status !== "completed") {
			return errorResp(409, "SEQUENCE_VIOLATION", `Level ${levelNum - 1} must be completed before Level ${levelNum}.`, env, null, request);
		}
	}
	if (isOfflineSync) {
		await env.DB.prepare("UPDATE campaign_runs SET is_interrupted = 1, interrupt_reason = 'offline_sync' WHERE run_id = ?").bind(run.run_id).run();
	}
	const ts = nowIso(env);
	const existing = await env.DB.prepare("SELECT * FROM level_results WHERE run_id = ? AND level_number = ?").bind(run.run_id, levelNum).first();
	let resultId;
	let attempts = 1;
	if (existing) {
		resultId = existing.result_id;
		attempts = Number(existing.attempts) + 1;
		const nextRetries = Number(existing.retries) + (body.data.is_retry ? 1 : 0);
		await env.DB.prepare("UPDATE level_results SET attempts = ?, retries = ?, last_resume_at = ? WHERE result_id = ?").bind(attempts, nextRetries, ts, resultId).run();
		if (body.data.is_retry) {
			await env.DB.prepare("UPDATE campaign_runs SET retries = retries + 1, last_heartbeat_at = ? WHERE run_id = ?").bind(ts, run.run_id).run();
		}
	} else {
		resultId = "lvl_" + randomHex(12);
		await env.DB.prepare(
			"INSERT INTO level_results (result_id, run_id, player_id, level_number, start_timestamp, last_resume_at, attempts, completion_status, verification_status) " +
			"VALUES (?, ?, ?, ?, ?, ?, 1, 'in_progress', 'pending')"
		).bind(resultId, run.run_id, player.player_id, levelNum, ts, ts).run();
	}
	const startedCount = await env.DB.prepare("SELECT COUNT(*) AS cnt FROM level_results WHERE run_id = ?").bind(run.run_id).first();
	await env.DB.prepare("UPDATE campaign_runs SET levels_started = ?, is_paused = 0, paused_at = NULL, last_heartbeat_at = ? WHERE run_id = ?")
		.bind(Math.min(TOTAL_LEVELS, Number(startedCount.cnt || 0)), ts, run.run_id).run();
	return jsonResp(200, { ok: true, level_result: { result_id: resultId, run_id: run.run_id, run_type: run.run_type, level_number: levelNum, attempts, start_timestamp: existing ? existing.start_timestamp : ts, completion_status: existing ? existing.completion_status : "in_progress" } }, env, request);
}

async function handleLevelComplete(request, env, player) {
	const idem = getIdemHeader(request);
	const scopeKey = idem ? `lvl_done:${player.player_id}:${idem}` : null;
	if (scopeKey) {
		const cached = await readIdempotency(env, scopeKey);
		if (cached) return jsonResp(cached.status, cached.body, env, request);
	}
	const body = await parseJsonBody(request);
	if (!body.ok) return errorResp(400, "INVALID_JSON", body.message, env, null, request);
	const run = await getOwnedRun(env, body.data.run_id, player.player_id);
	if (!run) return errorResp(404, "RUN_NOT_FOUND", "Campaign run not found.", env, null, request);
	if (run.completion_status !== "in_progress") return errorResp(409, "RUN_CLOSED", "Run is already finalized.", env, null, request);
	const levelNum = Math.floor(Number(body.data.level_number));
	if (!Number.isInteger(levelNum) || levelNum < 1 || levelNum > TOTAL_LEVELS) return errorResp(400, "INVALID_LEVEL", "level_number must be 1 to 16.", env, null, request);
	const lr = await env.DB.prepare("SELECT * FROM level_results WHERE run_id = ? AND level_number = ?").bind(run.run_id, levelNum).first();
	if (!lr) return errorResp(409, "LEVEL_NOT_STARTED", `Level ${levelNum} has not been started in this run.`, env, null, request);
	if (lr.completion_status === "completed") return errorResp(409, "DUPLICATE_SUBMISSION", `Level ${levelNum} is already completed.`, env, null, request);
	if (run.run_type === "campaign" && levelNum > 1) {
		const prev = await env.DB.prepare("SELECT completion_status FROM level_results WHERE run_id = ? AND level_number = ?").bind(run.run_id, levelNum - 1).first();
		if (!prev || prev.completion_status !== "completed") {
			return errorResp(409, "SEQUENCE_VIOLATION", `Level ${levelNum - 1} must be completed before Level ${levelNum}.`, env, null, request);
		}
	}

	const tMs = nowMs(env);
	await accrueRunActiveTime(env, run, tMs);
	const refreshedLr = await env.DB.prepare("SELECT * FROM level_results WHERE result_id = ?").bind(lr.result_id).first();
	const serverElapsed = Number(refreshedLr.server_tracked_seconds || 0);
	const rawClientSec = Number(body.data.active_play_seconds);
	if (!Number.isFinite(rawClientSec) || rawClientSec <= 0 || rawClientSec > MAX_LEVEL_SECONDS) {
		return errorResp(400, "INVALID_DURATION", "active_play_seconds must be a positive realistic duration.", env, null, request);
	}
	const deaths = clampNonNegInt(body.data.deaths, 10000);
	const retries = clampNonNegInt(body.data.retries, 10000);
	const shard = body.data.shard_collected ? 1 : 0;
	const minSec = minLevelSeconds(env, levelNum);
	const isInterrupted = Boolean(body.data.offline_sync) || Boolean(body.data.is_interrupted) || Number(run.is_interrupted) === 1;
	const authoritativeSec = isInterrupted ? rawClientSec : Math.max(rawClientSec, Math.max(0, serverElapsed - CLOCK_SKEW_TOLERANCE_SEC));

	let verificationStatus = "verified";
	let note = null;
	if (rawClientSec < minSec) {
		verificationStatus = "unverified";
		note = `Duration ${rawClientSec.toFixed(1)}s below minimum ${minSec.toFixed(1)}s`;
	} else if (isInterrupted) {
		verificationStatus = "offline_synced";
		note = "Interrupted or offline connectivity excluded from competitive rankings";
	} else if (serverElapsed > 0 && rawClientSec + CLOCK_SKEW_TOLERANCE_SEC < serverElapsed * 0.5) {
		verificationStatus = "unverified";
		note = "Client duration diverged sharply below server-tracked interval";
	}
	if (isInterrupted) {
		await env.DB.prepare("UPDATE campaign_runs SET is_interrupted = 1, interrupt_reason = 'offline_or_interrupted' WHERE run_id = ?").bind(run.run_id).run();
	}

	const ts = new Date(tMs).toISOString();
	await env.DB.prepare(
		"UPDATE level_results SET completion_timestamp = ?, active_play_seconds = ?, deaths = ?, retries = ?, shard_collected = ?, completion_status = 'completed', verification_status = ? WHERE result_id = ?"
	).bind(ts, authoritativeSec, deaths, retries, shard, verificationStatus, lr.result_id).run();

	const agg = await env.DB.prepare(
		"SELECT COUNT(*) AS comp_cnt, COALESCE(SUM(active_play_seconds), 0) AS total_sec, COALESCE(SUM(deaths), 0) AS total_deaths, COALESCE(SUM(retries), 0) AS total_retries, COALESCE(SUM(shard_collected), 0) AS total_shards FROM level_results WHERE run_id = ? AND completion_status = 'completed'"
	).bind(run.run_id).first();
	await env.DB.prepare(
		"UPDATE campaign_runs SET levels_completed = ?, total_active_seconds = ?, deaths = ?, retries = ?, shards = ?, last_heartbeat_at = ? WHERE run_id = ?"
	).bind(Number(agg.comp_cnt || 0), Number(agg.total_sec || 0), Number(agg.total_deaths || 0), Number(agg.total_retries || 0), Math.min(4, Number(agg.total_shards || 0)), ts, run.run_id).run();

	const respBody = {
		ok: true,
		level_result: {
			result_id: lr.result_id, run_id: run.run_id, run_type: run.run_type, level_number: levelNum,
			active_play_seconds: authoritativeSec, server_tracked_seconds: serverElapsed,
			completion_timestamp: ts, deaths, retries, shard_collected: Boolean(shard),
			completion_status: "completed", verification_status: verificationStatus, note,
		},
		run_levels_completed: Number(agg.comp_cnt || 0),
	};
	const stored = await saveIdempotency(env, scopeKey, player.player_id, "/v1/levels/complete", 200, respBody);
	const out = stored || { status: 200, body: respBody };
	return jsonResp(out.status, out.body, env, request);
}

async function handleRunComplete(request, env, player) {
	const idem = getIdemHeader(request);
	const scopeKey = idem ? `run_done:${player.player_id}:${idem}` : null;
	if (scopeKey) {
		const cached = await readIdempotency(env, scopeKey);
		if (cached) return jsonResp(cached.status, cached.body, env, request);
	}
	const body = await parseJsonBody(request);
	if (!body.ok) return errorResp(400, "INVALID_JSON", body.message, env, null, request);
	const run = await getOwnedRun(env, body.data.run_id, player.player_id);
	if (!run) return errorResp(404, "RUN_NOT_FOUND", "Campaign run not found.", env, null, request);
	if (run.run_type !== "campaign") {
		return errorResp(422, "STANDALONE_RUN", "Standalone Chapter Select runs cannot enter full campaign rankings.", env, null, request);
	}
	if (run.completion_status === "completed") return errorResp(409, "DUPLICATE_SUBMISSION", "Campaign run already finalized.", env, null, request);

	const lvls = (await env.DB.prepare(
		"SELECT level_number, active_play_seconds, deaths, retries, shard_collected, completion_status, verification_status FROM level_results WHERE run_id = ? ORDER BY level_number ASC"
	).bind(run.run_id).all()).results || [];
	const completedNums = new Set();
	let allVerified = Number(run.is_interrupted) === 0;
	let totalSec = 0; let totalDeaths = 0; let totalRetries = 0; let totalShards = 0;
	for (const lr of lvls) {
		if (lr.completion_status === "completed") {
			completedNums.add(Number(lr.level_number));
			totalSec += Number(lr.active_play_seconds || 0);
			totalDeaths += Number(lr.deaths || 0);
			totalRetries += Number(lr.retries || 0);
			totalShards += Number(lr.shard_collected || 0);
			if (lr.verification_status !== "verified") allVerified = false;
		}
	}
	const missing = [];
	for (let i = 1; i <= TOTAL_LEVELS; i++) {
		if (!completedNums.has(i)) missing.push(i);
	}
	if (missing.length > 0) {
		return errorResp(422, "INCOMPLETE_CAMPAIGN", "All 16 levels (L01-L16) must be completed.", env, { missing_levels: missing }, request);
	}
	const verificationStatus = allVerified ? "verified" : "unverified";
	const ts = nowIso(env);
	await env.DB.prepare(
		"UPDATE campaign_runs SET completion_timestamp = ?, total_active_seconds = ?, levels_completed = ?, deaths = ?, retries = ?, shards = ?, completion_status = 'completed', verification_status = ?, is_paused = 0, last_heartbeat_at = ? WHERE run_id = ?"
	).bind(ts, totalSec, TOTAL_LEVELS, totalDeaths, totalRetries, Math.min(4, totalShards), verificationStatus, ts, run.run_id).run();

	let fastestRank = null; let firstRank = null;
	if (verificationStatus === "verified" && Number(player.public_leaderboard_opt_in) === 1) {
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
			run_id: run.run_id, run_type: run.run_type, completion_timestamp: ts,
			total_active_seconds: totalSec, levels_completed: TOTAL_LEVELS,
			deaths: totalDeaths, retries: totalRetries, shards: Math.min(4, totalShards),
			difficulty: run.difficulty, completion_status: "completed",
			verification_status: verificationStatus,
			fastest_rank: fastestRank, first_finisher_rank: firstRank,
		},
	};
	const stored = await saveIdempotency(env, scopeKey, player.player_id, "/v1/runs/complete", 200, respBody);
	const out = stored || { status: 200, body: respBody };
	return jsonResp(out.status, out.body, env, request);
}

async function handleStats(env, player, request) {
	const runs = (await env.DB.prepare("SELECT * FROM campaign_runs WHERE player_id = ? ORDER BY start_timestamp DESC").bind(player.player_id).all()).results || [];
	const lvls = (await env.DB.prepare("SELECT * FROM level_results WHERE player_id = ?").bind(player.player_id).all()).results || [];
	const fRows = await computeFastestRows(env);
	const ffRows = await computeFirstFinisherRows(env);
	const myFast = fRows.find((r) => r.player_id === player.player_id);
	const myFirst = ffRows.find((r) => r.player_id === player.player_id);

	const startedSet = new Set(); const completedSet = new Set();
	const perLevel = [];
	for (let n = 1; n <= TOTAL_LEVELS; n++) {
		const sub = lvls.filter((r) => Number(r.level_number) === n);
		if (sub.length > 0) startedSet.add(n);
		let bestTime = null; let totalAttempts = 0; let totalDeaths = 0; let shardGot = false; let bestVerif = "pending"; let anyDone = false;
		for (const row of sub) {
			totalAttempts += Number(row.attempts || 0);
			totalDeaths += Number(row.deaths || 0);
			if (Number(row.shard_collected) === 1) shardGot = true;
			if (row.completion_status === "completed") {
				anyDone = true; completedSet.add(n);
				const t = Number(row.active_play_seconds || 0);
				if (bestTime === null || t < bestTime) { bestTime = t; bestVerif = row.verification_status; }
			}
		}
		perLevel.push({
			level_number: n,
			status: anyDone ? (bestVerif === "verified" ? "VERIFIED" : bestVerif.toUpperCase()) : (sub.length > 0 ? "IN_PROGRESS" : "NOT_STARTED"),
			best_time_seconds: bestTime, attempts: totalAttempts, deaths: totalDeaths,
			shard_collected: shardGot, verification_status: bestVerif,
		});
	}
	const finished = perLevel.filter((l) => l.best_time_seconds !== null);
	let fastestLevel = null; let slowestLevel = null;
	if (finished.length > 0) {
		const sorted = [...finished].sort((a, b) => a.best_time_seconds - b.best_time_seconds);
		fastestLevel = { level_number: sorted[0].level_number, seconds: sorted[0].best_time_seconds };
		slowestLevel = { level_number: sorted[sorted.length - 1].level_number, seconds: sorted[sorted.length - 1].best_time_seconds };
	}
	let totalActiveSec = 0; let totalDeathsAll = 0; let totalRetriesAll = 0; let maxShards = 0;
	let latestDifficulty = runs.length > 0 ? runs[0].difficulty : "medium";
	for (const r of runs) {
		totalActiveSec += Number(r.total_active_seconds || 0);
		totalDeathsAll += Number(r.deaths || 0);
		totalRetriesAll += Number(r.retries || 0);
		maxShards = Math.max(maxShards, Number(r.shards || 0));
	}
	return jsonResp(200, {
		ok: true, source: "LIVE", updated_at: nowIso(env),
		stats: {
			display_name: player.display_name,
			public_leaderboard_opt_in: Boolean(player.public_leaderboard_opt_in),
			global_rank: myFast ? Number(myFast.rank) : null,
			first_finisher_rank: myFirst ? Number(myFirst.rank) : null,
			total_ranked_players: fRows.length,
			levels_started: startedSet.size,
			levels_completed: completedSet.size,
			completion_pct: Math.round((completedSet.size / TOTAL_LEVELS) * 1000) / 10,
			total_active_seconds: totalActiveSec,
			total_deaths: totalDeathsAll, total_retries: totalRetriesAll, total_sessions: runs.length,
			difficulty: myFast ? myFast.difficulty : latestDifficulty,
			shards_collected: maxShards,
			best_campaign_time: myFast ? Number(myFast.total_active_seconds) : null,
			best_campaign_rank: myFast ? Number(myFast.rank) : null,
			completion_date: myFast ? myFast.completion_timestamp : (myFirst ? myFirst.completion_timestamp : null),
			fastest_level: fastestLevel, slowest_level: slowestLevel,
			levels: perLevel,
		},
	}, env, request);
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
				const origin = request.headers.get("Origin") || "";
				const cors = getCorsHeaders(request, env);
				if (origin && !cors["Access-Control-Allow-Origin"]) {
					return new Response(null, { status: 403, headers: { "Vary": "Origin" } });
				}
				return new Response(null, { status: 204, headers: cors });
			}
			if (!env || !env.DB) {
				return errorResp(503, "DB_UNAVAILABLE", "Database binding is not configured.", env, null, request);
			}
			if (path !== "/v1/health") {
				const ipBucket = await getClientIpBucket(request, env);
				const limit = Number((env && env.RATE_LIMIT_PER_MIN) || 120);
				if (!(await checkRateLimit(env, `ip:${ipBucket}`, limit))) {
					return errorResp(429, "RATE_LIMITED", "Too many requests. Please slow down.", env, null, request);
				}
			}

			if (method === "GET" && path === "/v1/health") {
				resp = jsonResp(200, { ok: true, service: "jashu-eclipse-leaderboard", version: "2.0.0", ts: nowIso(env) }, env, request);
			} else if (method === "POST" && path === "/v1/profile/register") {
				resp = await handleRegister(request, env);
			} else if (method === "POST" && path === "/v1/auth/refresh") {
				resp = await handleRefresh(request, env);
			} else if (method === "POST" && path === "/v1/auth/recover") {
				resp = await handleRecover(request, env);
			} else if (method === "POST" && path === "/v1/account/delete/external") {
				resp = await handleExternalDelete(request, env);
			} else if (method === "GET" && path === "/v1/profile/me") {
				const auth = await authenticatePlayer(request, env);
				resp = auth.ok ? jsonResp(200, { ok: true, status: "VERIFIED", player: {
					display_name: auth.player.display_name, registered_at: auth.player.registered_at, last_seen: auth.player.last_seen,
					account_status: auth.player.account_status, public_leaderboard_opt_in: Boolean(auth.player.public_leaderboard_opt_in),
					terms_version: auth.player.terms_version, privacy_notice_version: auth.player.privacy_notice_version,
				} }, env, request) : errorResp(auth.status, auth.code, auth.message, env, null, request);
			} else if (method === "POST" && path === "/v1/auth/revoke-all") {
				const auth = await authenticatePlayer(request, env);
				resp = auth.ok ? await handleRevokeAll(env, auth.player, request) : errorResp(auth.status, auth.code, auth.message, env, null, request);
			} else if (method === "POST" && path === "/v1/privacy/consent") {
				const auth = await authenticatePlayer(request, env);
				resp = auth.ok ? await handleConsentUpdate(request, env, auth.player) : errorResp(auth.status, auth.code, auth.message, env, null, request);
			} else if (method === "POST" && path === "/v1/privacy/consent/withdraw") {
				const auth = await authenticatePlayer(request, env);
				resp = auth.ok ? await handleConsentWithdraw(env, auth.player, request) : errorResp(auth.status, auth.code, auth.message, env, null, request);
			} else if (method === "POST" && path === "/v1/privacy/leaderboard-opt-out") {
				const auth = await authenticatePlayer(request, env);
				resp = auth.ok ? await handleLeaderboardOptOut(env, auth.player, request) : errorResp(auth.status, auth.code, auth.message, env, null, request);
			} else if (method === "POST" && path === "/v1/profile/correction") {
				const auth = await authenticatePlayer(request, env);
				resp = auth.ok ? await handleProfileCorrection(request, env, auth.player) : errorResp(auth.status, auth.code, auth.message, env, null, request);
			} else if (method === "GET" && path === "/v1/account/export") {
				const auth = await authenticatePlayer(request, env);
				resp = auth.ok ? await handleExport(env, auth.player, request) : errorResp(auth.status, auth.code, auth.message, env, null, request);
			} else if (method === "POST" && path === "/v1/account/delete/request") {
				const auth = await authenticatePlayer(request, env);
				resp = auth.ok ? await handleDeleteRequest(request, env, auth.player) : errorResp(auth.status, auth.code, auth.message, env, null, request);
			} else if (method === "POST" && path === "/v1/account/delete/confirm") {
				const auth = await authenticatePlayer(request, env);
				resp = auth.ok ? await handleDeleteConfirm(request, env, auth.player) : errorResp(auth.status, auth.code, auth.message, env, null, request);
			} else if (method === "POST" && path === "/v1/moderation/report") {
				const auth = await authenticatePlayer(request, env);
				resp = auth.ok ? await handleModerationReport(request, env, auth.player) : errorResp(auth.status, auth.code, auth.message, env, null, request);
			} else if (method === "POST" && path === "/v1/moderation/block") {
				const auth = await authenticatePlayer(request, env);
				resp = auth.ok ? await handleModerationBlock(request, env, auth.player) : errorResp(auth.status, auth.code, auth.message, env, null, request);
			} else if (method === "GET" && path === "/v1/moderation/queue") {
				const ma = authenticateModerator(request, env);
				resp = ma.ok ? await handleModerationQueue(env, request) : errorResp(ma.status, ma.code, ma.message, env, null, request);
			} else if (method === "POST" && path === "/v1/moderation/action") {
				const ma = authenticateModerator(request, env);
				resp = ma.ok ? await handleModerationAction(request, env) : errorResp(ma.status, ma.code, ma.message, env, null, request);
			} else if (method === "POST" && path === "/v1/runs/start") {
				const auth = await authenticatePlayer(request, env);
				resp = auth.ok ? await handleRunStart(request, env, auth.player) : errorResp(auth.status, auth.code, auth.message, env, null, request);
			} else if (method === "POST" && path === "/v1/runs/heartbeat") {
				const auth = await authenticatePlayer(request, env);
				resp = auth.ok ? await handleRunHeartbeat(request, env, auth.player) : errorResp(auth.status, auth.code, auth.message, env, null, request);
			} else if (method === "POST" && path === "/v1/runs/pause") {
				const auth = await authenticatePlayer(request, env);
				resp = auth.ok ? await handleRunPause(request, env, auth.player) : errorResp(auth.status, auth.code, auth.message, env, null, request);
			} else if (method === "POST" && path === "/v1/runs/resume") {
				const auth = await authenticatePlayer(request, env);
				resp = auth.ok ? await handleRunResume(request, env, auth.player) : errorResp(auth.status, auth.code, auth.message, env, null, request);
			} else if (method === "POST" && path === "/v1/levels/start") {
				const auth = await authenticatePlayer(request, env);
				resp = auth.ok ? await handleLevelStart(request, env, auth.player) : errorResp(auth.status, auth.code, auth.message, env, null, request);
			} else if (method === "POST" && path === "/v1/levels/complete") {
				const auth = await authenticatePlayer(request, env);
				resp = auth.ok ? await handleLevelComplete(request, env, auth.player) : errorResp(auth.status, auth.code, auth.message, env, null, request);
			} else if (method === "POST" && path === "/v1/runs/complete") {
				const auth = await authenticatePlayer(request, env);
				resp = auth.ok ? await handleRunComplete(request, env, auth.player) : errorResp(auth.status, auth.code, auth.message, env, null, request);
			} else if (method === "GET" && (path === "/v1/leaderboard/global" || path === "/v1/leaderboard/first-finishers" || /^\/v1\/leaderboard\/level\/\d+$/.test(path))) {
				const { page, limit, search } = parsePagination(url);
				if (search) {
					const ipBucket = await getClientIpBucket(request, env);
					const sLim = Number((env && env.SEARCH_LIMIT_PER_MIN) || 30);
					if (!(await checkRateLimit(env, `srch:${ipBucket}`, sLim))) {
						return errorResp(429, "RATE_LIMITED", "Too many search queries.", env, null, request);
					}
				}
				const selfId = await optionalPlayerId(request, env);
				const blockedSet = await getBlockedNamesSet(env, selfId);
				if (path === "/v1/leaderboard/global") {
					const rows = await computeFastestRows(env);
					resp = jsonResp(200, { ok: true, source: "LIVE", board: "fastest_campaign", ...paginateAndFindSelf(rows, page, limit, search, selfId, blockedSet) }, env, request);
				} else if (path === "/v1/leaderboard/first-finishers") {
					const rows = await computeFirstFinisherRows(env);
					resp = jsonResp(200, { ok: true, source: "LIVE", board: "first_finishers", ...paginateAndFindSelf(rows, page, limit, search, selfId, blockedSet) }, env, request);
				} else {
					const lvlNum = Number(path.split("/").pop());
					if (lvlNum < 1 || lvlNum > TOTAL_LEVELS) {
						resp = errorResp(400, "INVALID_LEVEL", "Level ID must be 1 to 16.", env, null, request);
					} else {
						const rows = await computeLevelBoardRows(env, lvlNum);
						resp = jsonResp(200, { ok: true, source: "LIVE", board: `level_${lvlNum}`, level_number: lvlNum, ...paginateAndFindSelf(rows, page, limit, search, selfId, blockedSet) }, env, request);
					}
				}
			} else if (method === "GET" && path === "/v1/players/me/stats") {
				const auth = await authenticatePlayer(request, env);
				resp = auth.ok ? await handleStats(env, auth.player, request) : errorResp(auth.status, auth.code, auth.message, env, null, request);
			} else {
				resp = errorResp(404, "NOT_FOUND", `Route not found: ${method} ${path}`, env, null, request);
			}
		} catch (err) {
			console.error(JSON.stringify({ level: "error", method, path, message: String(err && err.message || err) }));
			resp = errorResp(500, "INTERNAL_ERROR", "Internal server error.", env, null, request);
		}

		if (!(env && env.QUIET_LOGS === "1")) {
			console.log(JSON.stringify({ method, path, status: resp.status, ms: Date.now() - startMs }));
		}
		return resp;
	},
};

export { validateNickname };
