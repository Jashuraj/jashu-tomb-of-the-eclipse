# PRIVACY NOTICE (DRAFT)

> **STATUS: DRAFT — NOT COUNSEL-APPROVED — PUBLIC RELEASE BLOCKED.**
> Do not publish or enable live public data collection until every `[CREATOR/COUNSEL TO COMPLETE]` field is completed and approved by qualified counsel.

- **Document Version:** `1.0.0-draft`
- **Effective Date:** `[CREATOR/COUNSEL TO COMPLETE]`
- **Data Fiduciary / Controller:** `[CREATOR/COUNSEL TO COMPLETE]`
- **Address:** `[CREATOR/COUNSEL TO COMPLETE]`
- **Privacy & Grievance Officer / Contact:** `[CREATOR/COUNSEL TO COMPLETE]`
- **Response Timeframe:** `[CREATOR/COUNSEL TO COMPLETE]`
- **Public Policy URL:** `[CREATOR/COUNSEL TO COMPLETE]/privacy`

## 1. Plain-Language Summary
You can play *Jashu: Tomb of the Eclipse* **offline** without creating an online profile. If you are eligible (18+) and affirmatively enable the **optional online leaderboard**, we process your chosen nickname, a random player identifier, and gameplay completion data so your profile and rankings can synchronize and display to other players. We do **not** ask for your real name, email, phone number, home address, contacts, or precise GPS location. We do **not** say "we collect no personal data," because online nicknames, random identifiers, gameplay logs, and network metadata can identify a player or device.

## 2. Device-Only Data vs Server-Sent Data
### A. Stored Only on Your Device (Offline & Local)
- Campaign save progress, settings, difficulty, Expedition Coins, upgrades, HUD layout, and Chronicle history (`user://save_slot_1.json`).
- Offline pending submission queue until you opt in and connect online.
- Local Terms / Privacy / age-eligibility record.
- Authentication token (stored in platform secure vault where supported; never in save JSON or logs).

### B. Sent to Our Game Server (Only After Eligibility + Terms + Opt-In)
- Chosen explorer **nickname** (`display_name`, `normalized_name`).
- Random pseudonymous **player ID** (`player_id`).
- Hashed auth token, hashed one-time refresh token, and hashed recovery code (server stores SHA-256 hashes only, never plaintext).
- Consent ledger records: `terms_version`, `privacy_notice_version`, `public_leaderboard_consent`, UTC timestamp, locale, app version, platform, document revision hash, withdrawal status/time, and screen source.
- Campaign run and level events: `run_type` (`campaign` or `standalone`), `game_version`, `platform`, `difficulty`, level starts/completions, active gameplay seconds, server-tracked intervals, deaths, retries, Scarab Shards, pause/resume/heartbeat timestamps, completion status, and server validation status.
- Optional **profile correction**, **moderation reports**, **block list entries**, **data export requests**, and **account deletion requests** when submitted by you.

### C. Necessary Network Metadata / IP Processing
When your device contacts our server, our hosting/edge provider necessarily receives standard HTTP request metadata, including IP address, request timestamp, and user-agent/platform headers, to route HTTPS traffic and enforce rate limits. We avoid storing raw IP addresses in application logs and minimize/hash rate-limit bucket identifiers. We do **not** claim zero IP processing occurs.

## 3. Purposes & Legal Basis
- **Terms & Eligibility Enforcement:** required to enter the Game and prevent ineligible online accounts.
- **Online Profile, Verification & Leaderboards:** **optional affirmative consent** (public display defaults OFF).
- **Security, Rate Limiting & Anti-Cheat Validation:** protecting service integrity and fair play.
- **Moderation & Legal Rights Requests:** processing user reports, exports, corrections, and deletions.
- **No Analytics / Advertising:** this build contains **no** third-party analytics SDKs, behavioural profiling, or targeted ads.

## 4. Public vs Private Information
- **Public on Leaderboards (only if opted in):** rank, nickname, completion time, completion date/UTC timestamp (First Finishers), difficulty, deaths, and verification badge. Persistent `player_id`, tokens, consent logs, and moderation reports are **not** returned in public leaderboard rows.
- **Private (authenticated owner or authorized administrator only):** profile metadata, full L01-L16 stats, consent ledger, export payloads, recovery hashes, and moderation reports.

## 5. Processors, Hosting Location & Cross-Border Access
- Planned hosting/database provider: **Cloudflare Workers + Cloudflare D1** (`[CREATOR/COUNSEL TO COMPLETE]` — confirm contract, DPA, and sub-processors).
- **Cloudflare D1 Location Limitation:** Cloudflare D1 automatic placement locates the primary near the creating request; supported jurisdiction constraints are `EU`, `FedRAMP`, and `US` only. There is **no India-only D1 jurisdiction** option. Jurisdiction is fixed at database creation.
- **Actual Production Region / Data Residency:** `[CREATOR/COUNSEL TO COMPLETE]`. Do not treat D1 as India-hosted.
- Cross-border transfers/access safeguards: `[CREATOR/COUNSEL TO COMPLETE]`.

## 6. Retention & Deletion
- Active online profiles and runs: `[CREATOR/COUNSEL TO COMPLETE]`.
- Withdrawn/opted-out public rows: hidden/removed from public leaderboards immediately on server receipt.
- Deleted accounts: tokens revoked immediately; public rows removed; profile/runs/levels deleted or irreversibly de-identified except narrowly required legal/security retention (`[CREATOR/COUNSEL TO COMPLETE]`).
- Moderation reports and audit logs: `[CREATOR/COUNSEL TO COMPLETE]`.
- Backups purge window: `[CREATOR/COUNSEL TO COMPLETE]`.
- External deletion URL (usable after uninstall): `[CREATOR/COUNSEL TO COMPLETE]/delete-account`.

## 7. Security & Incident Notification
We use HTTPS, SHA-256 hashed bearer/refresh/recovery tokens, parameterized SQL, strict CORS allowlisting, concurrency-safe rate limits, and owner-only authorization checks. No system guarantees absolute security. See `legal/SECURITY_AND_BREACH_RUNBOOK.md` for breach-response readiness.

## 8. Children's Privacy & Age Policy
See [CHILD_SAFETY_AND_AGE_POLICY_DRAFT.md](CHILD_SAFETY_AND_AGE_POLICY_DRAFT.md). Under the conservative release default, online leaderboards and public profiles are **adults-only (18+)** until a counsel-approved verifiable parental-consent system exists. Users selecting under 18 or unknown eligibility remain strictly offline with zero telemetry transmitted.

## 9. Your Rights & How to Exercise Them
Open **Privacy & Data Settings** in the Title Menu or Pause/Profile screen to:
- View accepted policy versions and sync status.
- Turn public leaderboard visibility ON/OFF or withdraw optional consent.
- Request a copy/export of your server-held data (`GET /v1/account/export`).
- Request profile correction (`POST /v1/profile/correction`).
- Request and confirm permanent account deletion (`POST /v1/account/delete/request` and `/confirm`).
- Report a nickname or block a player from your view.
- Contact our grievance/privacy channel at `[CREATOR/COUNSEL TO COMPLETE]`.
