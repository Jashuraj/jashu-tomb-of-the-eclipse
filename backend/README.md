# JASHU Global Leaderboard Backend — Operations & Security README (T-048)

> **PUBLIC RELEASE STATUS: `BLOCKED`**
> **LIVE CLOUDFLARE DEPLOYMENT STATUS: `NOT DEPLOYED`** (`backend/wrangler.toml` still has placeholder `database_id`; `data/legal/release_config.json` has empty `api_base_url`).

## Architecture
- **Runtime:** Cloudflare Workers (`backend/src/worker.js`) + Cloudflare D1 (`backend/migrations/0001_init.sql`, `0002_t048_compliance_security.sql`).
- **Local Verification Harness:** `backend/dev_server.mjs` runs the exact Worker handler against Node `node:sqlite`.
- **D1 Location Disclosure:** Cloudflare D1 automatic placement creates the primary database near the creating request. Supported explicit jurisdiction constraints are `EU`, `FedRAMP`, and `US` only. **No India-only D1 jurisdiction exists.** Jurisdiction is fixed at creation. Choose before creating the production DB.

## Migrations
1. `0001_init.sql`: `players`, `campaign_runs`, `level_results`, `idempotency_keys`, `rate_limits`.
2. `0002_t048_compliance_security.sql`: `public_leaderboard_opt_in`, `age_verified_18_plus`, `terms_version`, `privacy_notice_version`, `recovery_hash`, `token_version`, `run_type`, `is_interrupted`, `refresh_tokens`, `consent_records`, `deletion_requests`, `moderation_reports`, `player_blocks`.

## Deployment Steps (After Legal Blocker Sign-Off & D1 Region Choice)
```powershell
npx wrangler login
# Staging first (choose --location / --jurisdiction deliberately!)
npx wrangler d1 create jashu-eclipse-db-staging
npx wrangler d1 migrations apply jashu-eclipse-db-staging --env staging --remote
npx wrangler secret put ADMIN_MODERATION_TOKEN --env staging
npx wrangler secret put IP_HASH_SALT --env staging
npx wrangler deploy --env staging
```
Then put the real staging/production HTTPS URL and exact `ALLOWED_ORIGINS` into `backend/wrangler.toml` and `data/legal/release_config.json`, run live 2-player smoke tests, and rebuild exports via `tools/build_release.ps1`.

## Token, Recovery & Moderation Model
- Short-lived access tokens (`24h`), one-time rotating refresh tokens (`90d`, replay revokes token family), and one-time recovery code (`jrec_...`) hashed via SHA-256.
- Client removes `OS.get_unique_id()` keying and plaintext disk fallbacks; platforms without native hardware vaults run fail-closed (in-memory session / re-auth).
- Moderator endpoints (`/v1/moderation/queue`, `/v1/moderation/action`) require `ADMIN_MODERATION_TOKEN` (never in client builds).

## Limitations & Anti-Cheat Honesty
- Rankings are **SERVER-VALIDATED** under documented checks (L01-L16 sequence for `campaign` runs, individual level validation for `standalone` runs, active-play accounting, heartbeat continuity, minimum durations, duplicate rejection, and interruption exclusion).
- Gameplay physics execute locally on client devices; a modified client could still manipulate inputs. Do **not** claim cheat-proof protection.
- Public leaderboard rows omit persistent `player_id`, tokens, hashes, and internal moderation fields.
