// Comprehensive end-to-end backend test suite executing the real Cloudflare Worker
// against real SQLite (backend/migrations/0001_init.sql) with PRAGMA foreign_keys = ON.
import assert from "node:assert/strict";
import worker from "../src/worker.js";
import { createSqliteD1 } from "../dev_server.mjs";

let passed = 0;
function check(cond, msg) {
	assert.ok(cond, msg);
	passed++;
}

async function req(env, method, path, body = null, token = null, headers = {}, ip = "10.0.0.1") {
	const h = { "X-Forwarded-For": ip, ...headers };
	if (token) h["Authorization"] = `Bearer ${token}`;
	if (body !== null) h["Content-Type"] = "application/json";
	const res = await worker.fetch(new Request(`https://api.jashu.test${path}`, {
		method,
		headers: h,
		body: body !== null ? JSON.stringify(body) : undefined,
	}), env);
	const data = await res.json();
	return { status: res.status, data };
}

async function completeFullCampaign(env, clock, token, levelSecs, opts = {}) {
	const start = await req(env, "POST", "/v1/runs/start", {
		game_version: "1.0.0",
		platform: opts.platform || "windows",
		difficulty: opts.difficulty || "medium",
	}, token, {}, opts.ip || "10.0.0.2");
	assert.equal(start.status, 201);
	const runId = start.data.run.run_id;
	const count = opts.count ?? 16;
	for (let lvl = 1; lvl <= count; lvl++) {
		const ls = await req(env, "POST", "/v1/levels/start", { run_id: runId, level_number: lvl }, token, {}, opts.ip || "10.0.0.2");
		assert.equal(ls.status, 200, `L${lvl} start failed: ${JSON.stringify(ls.data)}`);
		clock.ms += Math.round(levelSecs[lvl - 1] * 1000);
		if (opts.pauseGapOnLevel === lvl) {
			await req(env, "POST", "/v1/runs/pause", { run_id: runId }, token, {}, opts.ip || "10.0.0.2");
			clock.ms += 600_000; // 10 min paused — MUST NOT count!
			await req(env, "POST", "/v1/runs/resume", { run_id: runId }, token, {}, opts.ip || "10.0.0.2");
		}
		const shard = [4, 8, 14, 15].includes(lvl) && !opts.skipShards;
		const lc = await req(env, "POST", "/v1/levels/complete", {
			run_id: runId,
			level_number: lvl,
			active_play_seconds: levelSecs[lvl - 1],
			deaths: (opts.deathsPerLevel && opts.deathsPerLevel[lvl - 1]) || 0,
			retries: (opts.retriesPerLevel && opts.retriesPerLevel[lvl - 1]) || 0,
			shard_collected: shard,
			offline_sync: Boolean(opts.offlineSync),
		}, token, { "Idempotency-Key": `k_${runId}_${lvl}` }, opts.ip || "10.0.0.2");
		assert.equal(lc.status, 200, `L${lvl} complete failed: ${JSON.stringify(lc.data)}`);
	}
	const rc = await req(env, "POST", "/v1/runs/complete", { run_id: runId }, token, { "Idempotency-Key": `done_${runId}` }, opts.ip || "10.0.0.2");
	return { runId, rc };
}

async function main() {
	const d1 = createSqliteD1(":memory:");
	const clock = { ms: Date.parse("2026-12-27T18:00:00.000Z") };
	const env = {
		DB: d1,
		ENVIRONMENT: "production",
		ALLOWED_ORIGIN: "*",
		TOKEN_TTL_DAYS: "90",
		RATE_LIMIT_PER_MIN: "5000",
		REGISTER_LIMIT_PER_MIN: "500",
		QUIET_LOGS: "1",
		__NOW_MS: () => clock.ms,
	};

	// 1. Health check
	const health = await req(env, "GET", "/v1/health");
	check(health.status === 200 && health.data.ok === true, "health endpoint OK");

	// 2. Nickname validation rules
	const badNames = ["ab", "this_name_is_way_too_long", "<script>", "Jashu!", "admin", "bad_fuck", "Jashu\u200B", "J\u0430shu"];
	for (const n of badNames) {
		const r = await req(env, "POST", "/v1/profile/register", { nickname: n }, null, {}, "10.1.0.1");
		check(r.status === 400, `rejected invalid nickname ${JSON.stringify(n)} (got ${r.status})`);
	}

	// 3. Player A registers + idempotency replay + duplicate case-insensitive rejection
	const regA = await req(env, "POST", "/v1/profile/register", { nickname: "Explorer_A" }, null, { "Idempotency-Key": "idem_a" }, "10.2.0.1");
	check(regA.status === 201 && regA.data.status === "VERIFIED", "Player A registered");
	const tokA = regA.data.auth.token;
	const idA = regA.data.player.player_id;
	check(idA.startsWith("plr_") && tokA.startsWith("jsh_"), "pseudonymous ID + token issued");

	const regAReplay = await req(env, "POST", "/v1/profile/register", { nickname: "Explorer_A" }, null, { "Idempotency-Key": "idem_a" }, "10.2.0.1");
	check(regAReplay.status === 201 && regAReplay.data.player.player_id === idA, "idempotent registration returns same identity");

	const regADup = await req(env, "POST", "/v1/profile/register", { nickname: "explorer_a" }, null, {}, "10.2.0.2");
	check(regADup.status === 409 && regADup.data.error.code === "NICKNAME_TAKEN", "case-insensitive duplicate rejected");

	// 4. Auth checks + token_hash never exposed
	const noAuth = await req(env, "GET", "/v1/profile/me");
	check(noAuth.status === 401, "unauthenticated profile rejected");
	const meA = await req(env, "GET", "/v1/profile/me", null, tokA);
	check(meA.status === 200 && meA.data.player.display_name === "Explorer_A" && !("token_hash" in meA.data.player), "profile restored without token_hash");

	// 5. Player A completes ALL 16 levels FIRST (slower: 16 * 120s = 1920s) + 10 min pause gap excluded!
	const secsA = Array(16).fill(120);
	const resA = await completeFullCampaign(env, clock, tokA, secsA, { difficulty: "medium", platform: "windows", pauseGapOnLevel: 5 });
	check(resA.rc.status === 200 && resA.rc.data.run.verification_status === "verified", "Player A full 16-level run verified");
	check(Math.abs(resA.rc.data.run.total_active_seconds - 1920) < 0.01, `paused 10 min excluded from total (${resA.rc.data.run.total_active_seconds})`);
	check(resA.rc.data.run.shards === 4, "all 4 Scarab Shards tracked");

	// 6. Player B registers later & finishes SECOND, but FASTER (16 * 90s = 1440s) on Android
	clock.ms += 60_000;
	const regB = await req(env, "POST", "/v1/profile/register", { nickname: "NileRunner_B" }, null, {}, "10.3.0.1");
	check(regB.status === 201, "Player B registered");
	const tokB = regB.data.auth.token;
	const resB = await completeFullCampaign(env, clock, tokB, Array(16).fill(90), { difficulty: "hard", platform: "android", ip: "10.3.0.1" });
	check(resB.rc.status === 200 && resB.rc.data.run.fastest_rank === 1 && resB.rc.data.run.first_finisher_rank === 2, "B is #1 Fastest and #2 First Finisher");

	// 7. Player C completes only 15 levels — MUST BE EXCLUDED!
	const regC = await req(env, "POST", "/v1/profile/register", { nickname: "Partial_C" }, null, {}, "10.4.0.1");
	const resC = await completeFullCampaign(env, clock, regC.data.auth.token, Array(16).fill(60), { count: 15, ip: "10.4.0.1" });
	check(resC.rc.status === 422 && resC.rc.data.error.code === "INCOMPLETE_CAMPAIGN", "15-level run rejected from full leaderboard");

	// 8. Player D ties B exactly on active time (1440s), finishes later -> B stays ahead by timestamp
	const regD = await req(env, "POST", "/v1/profile/register", { nickname: "TieBreak_D" }, null, {}, "10.5.0.1");
	const resD = await completeFullCampaign(env, clock, regD.data.auth.token, Array(16).fill(90), { ip: "10.5.0.1" });
	check(resD.rc.data.run.fastest_rank === 2, "exact tie broken by earliest server completion timestamp");

	// 9. Duplicate submission rejection & sequence violation & impossible time rejection
	const dupDone = await req(env, "POST", "/v1/runs/complete", { run_id: resA.runId }, tokA, {}, "10.2.0.1");
	check(dupDone.status === 409, "duplicate campaign completion rejected");

	const seqRun = await req(env, "POST", "/v1/runs/start", { difficulty: "medium", platform: "web" }, tokA);
	const skipRes = await req(env, "POST", "/v1/levels/start", { run_id: seqRun.data.run.run_id, level_number: 3 }, tokA);
	check(skipRes.status === 409 && skipRes.data.error.code === "SEQUENCE_VIOLATION", "level skip rejected");

	await req(env, "POST", "/v1/levels/start", { run_id: seqRun.data.run.run_id, level_number: 1 }, tokA);
	const cheatLvl = await req(env, "POST", "/v1/levels/complete", { run_id: seqRun.data.run.run_id, level_number: 1, active_play_seconds: 0.4 }, tokA);
	check(cheatLvl.status === 200 && cheatLvl.data.level_result.verification_status === "unverified", "impossible 0.4s time marked unverified");

	// 10. Global Fastest & First Finishers independence check
	const fastest = await req(env, "GET", "/v1/leaderboard/global?limit=10", null, tokA);
	check(fastest.data.entries.length === 3, "only 3 verified full campaigns listed (15-level & unverified excluded)");
	check(fastest.data.entries[0].display_name === "NileRunner_B", "Fastest #1 is B");
	check(fastest.data.entries[1].display_name === "TieBreak_D", "Fastest #2 is D");
	check(fastest.data.entries[2].display_name === "Explorer_A", "Fastest #3 is A");
	check(!JSON.stringify(fastest.data).includes("token_hash"), "zero token_hash in global leaderboard");

	const firsts = await req(env, "GET", "/v1/leaderboard/first-finishers?limit=10", null, tokA);
	check(firsts.data.entries[0].display_name === "Explorer_A", "First Finisher #1 is A");
	check(firsts.data.entries[1].display_name === "NileRunner_B", "First Finisher #2 is B");

	// 11. Search + individual level board (L01, L14, L16)
	const srch = await req(env, "GET", "/v1/leaderboard/global?search=runner");
	check(srch.data.entries.length === 1 && srch.data.entries[0].display_name === "NileRunner_B", "nickname search works");
	check(!fastest.data.entries.some((e) => e.display_name === "Partial_C"), "Partial_C (15 levels) excluded from Fastest Campaign");
	check(!firsts.data.entries.some((e) => e.display_name === "Partial_C"), "Partial_C (15 levels) excluded from First Finishers");
	const l14Board = await req(env, "GET", "/v1/leaderboard/level/14?limit=5", null, tokA);
	check(l14Board.status === 200 && l14Board.data.entries[0].display_name === "Partial_C" && l14Board.data.entries[1].display_name === "NileRunner_B" && l14Board.data.entries[2].display_name === "TieBreak_D" && l14Board.data.entries[3].display_name === "Explorer_A", "L14 leaderboard sorted properly");

	// 12. Player stats full L01-L16 table
	const statsA = await req(env, "GET", "/v1/players/me/stats", null, tokA);
	check(statsA.status === 200 && statsA.data.stats.levels.length === 16, "stats contains all 16 levels");
	check(statsA.data.stats.levels_completed === 16 && statsA.data.stats.completion_pct === 100, "stats shows 16/16 100%");
	check(statsA.data.stats.global_rank === 3 && statsA.data.stats.first_finisher_rank === 1, "stats ranks match boards");

	// 13. Top 100 cap + own rank outside top 100 + pagination
	const seedIns = d1.raw.prepare(
		"INSERT INTO players (player_id, display_name, normalized_name, token_hash, token_expires_at, registered_at, last_seen, account_status) " +
		"VALUES (?, ?, ?, ?, '2027-06-01T00:00:00.000Z', '2026-12-27T18:00:00.000Z', '2026-12-27T18:00:00.000Z', 'active')"
	);
	const runIns = d1.raw.prepare(
		"INSERT INTO campaign_runs (run_id, player_id, game_version, platform, difficulty, start_timestamp, last_heartbeat_at, completion_timestamp, total_active_seconds, server_tracked_seconds, levels_started, levels_completed, completion_status, verification_status) " +
		"VALUES (?, ?, '1.0.0', 'windows', 'medium', '2026-12-27T18:00:00.000Z', '2026-12-27T18:30:00.000Z', '2026-12-27T18:30:00.000Z', ?, ?, 16, 16, 'completed', 'verified')"
	);
	for (let i = 1; i <= 102; i++) {
		const pid = `plr_seed_${i}`;
		seedIns.run(pid, `Scout_${i}`, `scout_${i}`, `hash_seed_${i}`);
		runIns.run(`run_seed_${i}`, pid, 1000 + i * 2, 1000 + i * 2);
	}
	const page4 = await req(env, "GET", "/v1/leaderboard/global?page=4&limit=25", null, tokA);
	check(page4.data.total === 100 && page4.data.total_ranked_players === 105, "top 100 cap enforced while counting 105 ranked");
	check(page4.data.my_entry && page4.data.my_entry.rank === 105 && page4.data.my_entry.display_name === "Explorer_A", "player rank outside top 100 returned in my_entry");

	// 14. Expired token rejection
	const expPlayer = await req(env, "POST", "/v1/profile/register", { nickname: "OldToken_X" }, null, {}, "10.6.0.1");
	d1.raw.prepare("UPDATE players SET token_expires_at = '2020-01-01T00:00:00.000Z' WHERE player_id = ?").run(expPlayer.data.player.player_id);
	const expCall = await req(env, "GET", "/v1/profile/me", null, expPlayer.data.auth.token);
	check(expCall.status === 401 && expCall.data.error.code === "TOKEN_EXPIRED", "expired token rejected with TOKEN_EXPIRED");

	// 15. Rate limit enforcement
	const rlEnv = { ...env, REGISTER_LIMIT_PER_MIN: "2" };
	await req(rlEnv, "POST", "/v1/profile/register", { nickname: "RL_One" }, null, {}, "10.9.9.9");
	await req(rlEnv, "POST", "/v1/profile/register", { nickname: "RL_Two" }, null, {}, "10.9.9.9");
	const rl3 = await req(rlEnv, "POST", "/v1/profile/register", { nickname: "RL_Three" }, null, {}, "10.9.9.9");
	check(rl3.status === 429 && rl3.data.error.code === "RATE_LIMITED", "rate limiting enforces 429");

	d1.close();
	console.log(`BACKEND TESTS PASSED: ${passed} checks`);
}

main().catch((err) => {
	console.error("BACKEND TEST FAILED:", err);
	process.exit(1);
});
