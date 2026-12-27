# JASHU Global Leaderboard Backend (Cloudflare Worker + D1)

Deploy-ready serverless backend for `JASHU: Tomb of the Eclipse` (Season 1: *The Second Crown*).

## Status
- **Source & Schema:** Complete (`src/worker.js`, `migrations/0001_init.sql`, `wrangler.toml`).
- **Local Verification:** Verified against Node built-in SQLite (`node:sqlite`) running the exact migration and Worker handler (`node backend/test/run_backend_tests.mjs`).
- **Cloudflare Live Deployment:** **BLOCKED** locally (`wrangler` CLI is not installed and no `CLOUDFLARE_API_TOKEN` / `CLOUDFLARE_ACCOUNT_ID` environment credentials are present).

## Endpoints (13 required + health)
- `GET /v1/health`
- `POST /v1/profile/register`
- `GET /v1/profile/me`
- `POST /v1/runs/start`
- `POST /v1/runs/heartbeat`
- `POST /v1/runs/pause`
- `POST /v1/runs/resume`
- `POST /v1/levels/start`
- `POST /v1/levels/complete`
- `POST /v1/runs/complete`
- `GET /v1/leaderboard/global` (Fastest Campaign — verified L01–L16 only)
- `GET /v1/leaderboard/first-finishers` (First Finishers — earliest UTC completion timestamp)
- `GET /v1/leaderboard/level/{level_id}` (L01–L16 individual boards)
- `GET /v1/players/me/stats` (full L01–L16 table + own ranks outside top 100)

## Deploy to Cloudflare (when credentials are ready)
```powershell
npm install -g wrangler
wrangler login
wrangler d1 create jashu-eclipse-db
# Copy returned database_id into backend/wrangler.toml
wrangler d1 migrations apply jashu-eclipse-db --remote
wrangler deploy
```
Set the deployed HTTPS URL as the game's `API_BASE_URL` via `SaveManager` / `OnlineLeaderboardService` config (`https://<worker>.workers.dev`). Zero admin credentials or service keys exist in Godot scripts, APKs, or Web exports.

## Local Dev Server
```powershell
node backend/dev_server.mjs
```

## Anti-Cheat & Client Timing Limitations (Honest Disclosure)
- The server never accepts arbitrary campaign total time; totals are summed strictly from persisted `level_results.active_play_seconds`.
- Sequence order (L01–L16), pause/resume gaps, heartbeat intervals, minimum level durations, duplicate submissions, and expired bearer tokens are enforced server-side.
- Because gameplay runs locally on player devices without authoritative server-side physics replay, a determined attacker with a modified client could still pause/throttle network clocks or wait out minimum durations. Stronger verification would require server-replayed input logs or platform attestation (Play Integrity API).
- Offline-synced runs are marked `offline_synced` / excluded from competitive `VERIFIED` boards to protect ranking integrity while never blocking offline play.
