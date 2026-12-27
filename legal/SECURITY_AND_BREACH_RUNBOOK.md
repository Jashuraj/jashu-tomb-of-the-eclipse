# SECURITY, ACCESS-CONTROL & BREACH RESPONSE RUNBOOK (DRAFT)

> **STATUS: DRAFT — NOT COUNSEL-APPROVED — PUBLIC RELEASE BLOCKED.**

## 1. Access Control & Least-Privilege Checklist
- [ ] **No client secrets:** Admin tokens (`ADMIN_MODERATION_TOKEN`), D1 credentials, signing keys, and service keys MUST live exclusively in Cloudflare Worker Secrets (`wrangler secret put`) or CI secrets — never in Godot scripts, APKs, PCKs, Web exports, or Git.
- [ ] **Moderator separation:** Privileged moderation routes (`/v1/moderation/queue`, `/v1/moderation/action`) require dedicated `ADMIN_MODERATION_TOKEN` (Bearer + constant-time compare). Player bearer tokens return `403`.
- [ ] **Owner checks:** Export, correction, consent withdrawal, opt-out, session revocation, and deletion verify authenticated `player_id` ownership server-side.
- [ ] **Public response minimization:** Leaderboard rows return rank, nickname, time, UTC completion time, difficulty, deaths, and verification badge only. Never expose `player_id`, `token_hash`, `refresh_hash`, `recovery_hash`, IP hashes, or internal notes.
- [ ] **Zero sensitive logging:** Never log `Authorization` headers, tokens, recovery codes, request bodies, or raw IP addresses.
- [ ] **SQL safety:** 100% parameterized queries; atomic `UPSERT ... RETURNING` rate-limit and idempotency handling.
- [ ] **Production IP trust:** Use `CF-Connecting-IP` only in production; hash IP with daily salt (`IP_HASH_SALT`) before rate-limit keying. Never trust client `X-Forwarded-For` in production.

## 2. Backup & Deletion Verification Plan
- Document Cloudflare D1 Time Travel / backup retention window (`[CREATOR/COUNSEL TO COMPLETE]`).
- Verify account deletion immediately revokes active & refresh tokens, removes leaderboard rows, clears player/run/level rows, and writes a minimal `deletion_requests` completion record.
- Re-run deletion smoke test against staging D1 before production launch.

## 3. Data-Breach / Security-Incident Workflow
1. **Contain (0-1 hr):** Rotate `ADMIN_MODERATION_TOKEN`, `IP_HASH_SALT`, and compromised keys; optionally disable write endpoints or raise rate limits; revoke affected player sessions.
2. **Assess (1-12 hrs):** Identify affected tables, timestamps, fields, and number of players using redacted logs and D1 audit queries.
3. **Counsel & Regulatory Assessment:** Validate exact statutory duties with qualified counsel before sending external notices. Note: India DPDP Rules 2025 describe **prompt notice to affected individuals** and a **detailed Board update within 72 hours** of becoming aware of a personal data breach (confirm exact operative date & scope with counsel).
4. **Notify & Remediate:** Issue clear plain-language notice via owned policy page / in-app notice if applicable; patch root cause; add regression tests; retain post-incident report per `[CREATOR/COUNSEL TO COMPLETE]`.

## 4. Security Test Checklist
- Parallel duplicate registration / idempotency race.
- Concurrent rate-limit boundary enforcement.
- Refresh-token rotation and replay detection (revokes token family on replay).
- Recovery-code one-time reset & old-token revocation.
- CORS allowlist strict origin check + `Vary: Origin`.
- Expired/revoked token returns `401`.
- Cross-player export/delete/correction blocked.
- Non-admin moderation route returns `403`.
- Public leaderboard omits `player_id` and private fields.
- Zero plaintext token written to disk or `save_slot_1.json`.
