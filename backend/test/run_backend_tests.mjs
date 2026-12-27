// T-048 comprehensive Worker + SQLite test suite (0001 + 0002 migrations).
// Tests compliance, age gating, opt-in/opt-out, refresh rotation & replay detection,
// recovery code, export ownership, in-app & external deletion, moderation/admin roles,
// strict CORS, atomic concurrency rate-limits/idempotency, standalone vs campaign,
// offline-interrupted exclusion, and zero player_id / private-field leakage.
import assert from "node:assert/strict";
import worker from "../src/worker.js";
import { createSqliteD1 } from "../dev_server.mjs";

let passed = 0;
function check(cond, msg) {
	assert.ok(cond, msg);
	passed++;
}

async function req(env, method, path, body = null, token = null, headers = {}, ip = "10.0.0.1") {
	const h = { "X-Forwarded-For": ip, "CF-Connecting-IP": ip, ...headers };
	if (token) h["Authorization"] = `Bearer ${token}`;
	if (body !== null) h["Content-Type"] = "application/json";
	const res = await worker.fetch(new Request(`https://api.jashu.test${path}`, {
		method,
		headers: h,
		body: body !== null ? JSON.stringify(body) : undefined,
	}), env);
	const raw = await res.text();
	return { status: res.status, headers: res.headers, data: raw ? JSON.parse(raw) : null };
}

async function completeRun(env, clock, token, secsArr, opts = {}) {
	const rs = await req(env, "POST", "/v1/runs/start", {
		game_version: "1.0.0",
		platform: opts.platform || "windows",
		difficulty: opts.difficulty || "medium",
		run_type: opts.run_type || "campaign",
	}, token, {}, opts.ip || "10.0.0.2");
	assert.equal(rs.status, 201, `run start failed: ${JSON.stringify(rs.data)}`);
	const rid = rs.data.run.run_id;
	const n = opts.count ?? 16;
	for (let l = 1; l <= n; l++) {
		const ls = await req(env, "POST", "/v1/levels/start", {
			run_id: rid, level_number: l, offline_sync: Boolean(opts.offline),
		}, token, {}, opts.ip || "10.0.0.2");
		assert.equal(ls.status, 200, `L${l} start failed: ${JSON.stringify(ls.data)}`);
		clock.ms += Math.round(secsArr[l - 1] * 1000);
		if (opts.pauseOn === l) {
			await req(env, "POST", "/v1/runs/pause", { run_id: rid }, token);
			clock.ms += 300_000;
			await req(env, "POST", "/v1/runs/resume", { run_id: rid }, token);
		}
		const lc = await req(env, "POST", "/v1/levels/complete", {
			run_id: rid, level_number: l, active_play_seconds: secsArr[l - 1],
			deaths: opts.deaths ? opts.deaths[l - 1] || 0 : 0,
			shard_collected: [4, 8, 14, 15].includes(l),
			is_interrupted: Boolean(opts.interrupted),
			offline_sync: Boolean(opts.offline),
		}, token, { "Idempotency-Key": `lc_${rid}_${l}` }, opts.ip || "10.0.0.2");
		assert.equal(lc.status, 200, `L${l} complete failed: ${JSON.stringify(lc.data)}`);
	}
	const rc = await req(env, "POST", "/v1/runs/complete", { run_id: rid }, token, { "Idempotency-Key": `rc_${rid}` }, opts.ip || "10.0.0.2");
	return { rid, rc };
}

async function main() {
	const d1 = createSqliteD1(":memory:");
	const clock = { ms: Date.parse("2026-12-27T18:00:00.000Z") };
	const env = {
		DB: d1,
		ENVIRONMENT: "production",
		ALLOWED_ORIGINS: "https://jashu.example.com",
		ACCESS_TOKEN_TTL_HOURS: "24",
		REFRESH_TOKEN_TTL_DAYS: "90",
		RATE_LIMIT_PER_MIN: "5000",
		REGISTER_LIMIT_PER_MIN: "500",
		SEARCH_LIMIT_PER_MIN: "200",
		REPORT_LIMIT_PER_MIN: "10",
		ADMIN_MODERATION_TOKEN: "adm_secret_test_token_1234567890",
		IP_HASH_SALT: "test_salt_987",
		QUIET_LOGS: "1",
		__NOW_MS: () => clock.ms,
	};

	// 1. CORS allowlist strictly enforced + Vary: Origin
	const okPre = await req(env, "OPTIONS", "/v1/health", null, null, { "Origin": "https://jashu.example.com" });
	check(okPre.status === 204 && okPre.headers.get("Access-Control-Allow-Origin") === "https://jashu.example.com" && okPre.headers.get("Vary") === "Origin", "allowlisted CORS preflight passes");
	const badPre = await req(env, "OPTIONS", "/v1/health", null, null, { "Origin": "https://evil.example.net" });
	check(badPre.status === 403 && !badPre.headers.get("Access-Control-Allow-Origin"), "disallowed CORS origin rejected");

	// 2. Age gate blocks under-18 / unknown registration
	const minorReg = await req(env, "POST", "/v1/profile/register", {
		nickname: "Young_Scout", age_verified_18_plus: false, terms_version: "1.0.0-draft", privacy_notice_version: "1.0.0-draft",
	});
	check(minorReg.status === 403 && minorReg.data.error.code === "AGE_INELIGIBLE", "under-18 / unknown age blocked from online registration");

	// 3. Parallel duplicate registration / idempotency safety
	const [dup1, dup2] = await Promise.all([
		req(env, "POST", "/v1/profile/register", { nickname: "Explorer_A", age_verified_18_plus: true, public_leaderboard_opt_in: true, terms_version: "1.0.0-draft", privacy_notice_version: "1.0.0-draft" }, null, { "Idempotency-Key": "race_a" }, "10.1.0.1"),
		req(env, "POST", "/v1/profile/register", { nickname: "Explorer_A", age_verified_18_plus: true, public_leaderboard_opt_in: true, terms_version: "1.0.0-draft", privacy_notice_version: "1.0.0-draft" }, null, { "Idempotency-Key": "race_a" }, "10.1.0.1"),
	]);
	check(dup1.status === 201 && dup2.status === 201 && dup1.data.player.player_id === dup2.data.player.player_id, "parallel idempotent register returns single identity");
	const tokA = dup1.data.auth.token;
	const refA = dup1.data.auth.refresh_token;
	const recA = dup1.data.auth.recovery_code;
	check(recA.startsWith("jrec_") && refA.startsWith("jrf_"), "issued refresh token and one-time recovery code");

	// 4. Register Player B (opted in) and Player C (opted OUT by default!)
	const regB = await req(env, "POST", "/v1/profile/register", { nickname: "FastRunner_B", age_verified_18_plus: true, public_leaderboard_opt_in: true, terms_version: "1.0.0-draft", privacy_notice_version: "1.0.0-draft" }, null, {}, "10.2.0.1");
	const tokB = regB.data.auth.token;
	const regC = await req(env, "POST", "/v1/profile/register", { nickname: "Private_C", age_verified_18_plus: true, terms_version: "1.0.0-draft", privacy_notice_version: "1.0.0-draft" }, null, {}, "10.3.0.1");
	check(regC.data.player.public_leaderboard_opt_in === false, "public leaderboard defaults OFF");

	// 5. Campaign runs: A finishes FIRST (slower), B finishes SECOND (faster), C opted out (hidden!)
	const rA = await completeRun(env, clock, tokA, Array(16).fill(120), { pauseOn: 5 });
	check(rA.rc.status === 200 && Math.abs(rA.rc.data.run.total_active_seconds - 1920) < 0.01, "Player A full campaign verified excluding pause");
	clock.ms += 60_000;
	const rB = await completeRun(env, clock, tokB, Array(16).fill(90), { difficulty: "hard", platform: "android" });
	check(rB.rc.data.run.fastest_rank === 1 && rB.rc.data.run.first_finisher_rank === 2, "B is #1 Fastest and #2 First Finisher");
	await completeRun(env, clock, regC.data.auth.token, Array(16).fill(60));

	// 6. Interrupted/offline run excluded from verified competitive board
	await completeRun(env, clock, tokA, Array(16).fill(50), { interrupted: true });

	// 7. Standalone Chapter Select L05 succeeds without sequence violation and cannot complete campaign
	const saStart = await req(env, "POST", "/v1/runs/start", { run_type: "standalone", difficulty: "medium", platform: "web" }, tokA);
	const saRid = saStart.data.run.run_id;
	const saL5 = await req(env, "POST", "/v1/levels/start", { run_id: saRid, level_number: 5 }, tokA);
	check(saL5.status === 200, "standalone Chapter Select L05 starts without sequence error");
	const saDone = await req(env, "POST", "/v1/levels/complete", { run_id: saRid, level_number: 5, active_play_seconds: 55.0 }, tokA);
	check(saDone.status === 200 && saDone.data.level_result.verification_status === "verified", "standalone L05 submits verified individual time");
	const saCamp = await req(env, "POST", "/v1/runs/complete", { run_id: saRid }, tokA);
	check(saCamp.status === 422 && saCamp.data.error.code === "STANDALONE_RUN", "standalone run cannot enter campaign leaderboard");

	// 8. Public leaderboard omits player_id & excludes opted-out C & interrupted runs
	const fastBoard = await req(env, "GET", "/v1/leaderboard/global", null, tokA);
	check(fastBoard.data.entries.length === 2, "only opted-in verified A and B appear (C and interrupted excluded)");
	check(!("player_id" in fastBoard.data.entries[0]) && !("token_hash" in fastBoard.data.entries[0]), "public leaderboard omits player_id and secrets");
	check(fastBoard.data.entries[0].display_name === "FastRunner_B" && fastBoard.data.entries[1].is_self === true, "Fastest order and is_self accurate");
	const firstBoard = await req(env, "GET", "/v1/leaderboard/first-finishers", null, tokA);
	check(firstBoard.data.entries[0].display_name === "Explorer_A", "First Finisher order independent");

	// 9. Opt-out / consent withdrawal immediately hides B from public leaderboard
	await req(env, "POST", "/v1/privacy/leaderboard-opt-out", {}, tokB);
	const afterOptOut = await req(env, "GET", "/v1/leaderboard/global", null, tokA);
	check(afterOptOut.data.entries.length === 1 && afterOptOut.data.entries[0].display_name === "Explorer_A", "opt-out removes B from public board immediately");

	// 10. Refresh rotation + replay detection revokes token family!
	const rot1 = await req(env, "POST", "/v1/auth/refresh", { refresh_token: refA });
	check(rot1.status === 200 && rot1.data.auth.token !== tokA, "refresh token rotates cleanly");
	const replay = await req(env, "POST", "/v1/auth/refresh", { refresh_token: refA });
	check(replay.status === 401 && replay.data.error.code === "REFRESH_REPLAY_DETECTED", "refresh replay detected and revoked");
	const deadAfterReplay = await req(env, "GET", "/v1/profile/me", null, rot1.data.auth.token);
	check(deadAfterReplay.status === 401, "rotated token invalidated after replay attack");

	// 11. Recovery code restores access & rotates recovery code
	const recRes = await req(env, "POST", "/v1/auth/recover", { nickname: "Explorer_A", recovery_code: recA });
	check(recRes.status === 200 && recRes.data.auth.recovery_code !== recA, "recovery code restores session and rotates");
	const tokA2 = recRes.data.auth.token;
	const recA2 = recRes.data.auth.recovery_code;

	// 12. Owner-only export & nickname correction (no hashes leaked)
	const exp = await req(env, "GET", "/v1/account/export", null, tokA2);
	check(exp.status === 200 && exp.data.profile.display_name === "Explorer_A" && exp.data.consent_records.length >= 1, "export returns player profile & consent ledger");
	check(!JSON.stringify(exp.data).includes("token_hash") && !JSON.stringify(exp.data).includes("recovery_hash"), "export omits internal token/recovery hashes");
	const corr = await req(env, "POST", "/v1/profile/correction", { new_nickname: "Explorer_Prime" }, tokA2);
	check(corr.status === 200 && corr.data.display_name === "Explorer_Prime", "profile correction updates nickname");

	// 13. Moderation report, block & strict admin role separation
	const rpt = await req(env, "POST", "/v1/moderation/report", { target_display_name: "FastRunner_B", reason: "other", note: "test" }, tokA2);
	check(rpt.status === 201 && rpt.data.status === "open", "moderation report stored");
	const playerModTry = await req(env, "GET", "/v1/moderation/queue", null, tokA2);
	check(playerModTry.status === 403, "player bearer token denied moderator queue");
	const modQueue = await req(env, "GET", "/v1/moderation/queue", null, env.ADMIN_MODERATION_TOKEN);
	check(modQueue.status === 200 && modQueue.data.reports.length === 1, "admin token accesses moderation queue");
	const modAct = await req(env, "POST", "/v1/moderation/action", { report_id: rpt.data.report_id, action: "dismiss" }, env.ADMIN_MODERATION_TOKEN);
	check(modAct.status === 200 && modAct.data.action === "dismiss", "admin dismisses report");

	// 14. In-app deletion request + confirm revokes tokens & erases data
	const dReq = await req(env, "POST", "/v1/account/delete/request", { reason: "qa_test" }, tokA2);
	check(dReq.status === 200 && dReq.data.confirm_token, "in-app delete confirmation token issued");
	const dConf = await req(env, "POST", "/v1/account/delete/confirm", { request_id: dReq.data.request_id, confirm_token: dReq.data.confirm_token }, tokA2);
	check(dConf.status === 200 && dConf.data.deleted === true, "in-app deletion completed");
	const goneA = await req(env, "GET", "/v1/profile/me", null, tokA2);
	check(goneA.status === 401, "deleted account token immediately invalid");
	const boardAfterDel = await req(env, "GET", "/v1/leaderboard/global");
	check(boardAfterDel.data.entries.length === 0, "deleted account removed from public board");

	// 15. External web deletion usable after uninstall (no app login token)
	const extDel = await req(env, "POST", "/v1/account/delete/external", { nickname: "Private_C", recovery_code: regC.data.auth.recovery_code });
	check(extDel.status === 200 && extDel.data.deleted === true, "external web deletion works with recovery code only");
	// Verify recovery code cannot double-delete
	const extDel2 = await req(env, "POST", "/v1/account/delete/external", { nickname: "Explorer_Prime", recovery_code: recA2 });
	check(extDel2.status === 401, "already-deleted account rejected cleanly");

	// 16. Atomic concurrent rate-limit test
	const rlEnv = { ...env, REGISTER_LIMIT_PER_MIN: "3" };
	const rlReqs = await Promise.all([1, 2, 3, 4, 5].map((i) =>
		req(rlEnv, "POST", "/v1/profile/register", { nickname: `RL_User_${i}`, age_verified_18_plus: true, terms_version: "1.0.0-draft", privacy_notice_version: "1.0.0-draft" }, null, {}, "10.9.9.9")
	));
	const c201 = rlReqs.filter((r) => r.status === 201).length;
	const c429 = rlReqs.filter((r) => r.status === 429).length;
	check(c201 === 3 && c429 === 2, `atomic rate-limit enforced under concurrency (201=${c201}, 429=${c429})`);

	d1.close();
	console.log(`BACKEND T-048 TESTS PASSED: ${passed} checks`);
}

main().catch((err) => {
	console.error("BACKEND T-048 TEST FAILED:", err);
	process.exit(1);
});
