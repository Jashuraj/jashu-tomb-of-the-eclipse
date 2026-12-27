# DATA RETENTION & DELETION POLICY (DRAFT)

> **STATUS: DRAFT — NOT COUNSEL-APPROVED — PUBLIC RELEASE BLOCKED.**
> Do not invent retention periods. Fill every `[CREATOR/COUNSEL TO COMPLETE]` duration before enabling production data collection.

## 1. Retention Schedule
| Data Category | Storage Location | Retention Period | Deletion / Expiry Behavior |
|---|---|---|---|
| Active Player Profile & Consent Ledger | Cloudflare D1 (`players`, `consent_records`) | `[CREATOR/COUNSEL TO COMPLETE]` | Hard-deleted or irreversibly de-identified on account deletion (except narrowly documented legal retention) |
| Campaign Runs & Level Results | Cloudflare D1 (`campaign_runs`, `level_results`) | `[CREATOR/COUNSEL TO COMPLETE]` | Hidden on opt-out; deleted on account deletion |
| Auth / Refresh / Recovery Token Hashes | Cloudflare D1 (`players`, `refresh_tokens`) | `[CREATOR/COUNSEL TO COMPLETE]` | Immediately revoked and purged on logout-all, rotation, or account deletion |
| Rate-Limit Buckets (hashed IP key) | Cloudflare D1 (`rate_limits`) | `[CREATOR/COUNSEL TO COMPLETE]` | Automatic periodic TTL cleanup; never stores raw IP |
| Idempotency Keys | Cloudflare D1 (`idempotency_keys`) | `[CREATOR/COUNSEL TO COMPLETE]` | Automatic periodic TTL cleanup |
| Moderation Reports & Blocks | Cloudflare D1 (`moderation_reports`, `player_blocks`) | `[CREATOR/COUNSEL TO COMPLETE]` | Restricted moderator access; blocks purged on account deletion |
| Deletion Request Audit Record | Cloudflare D1 (`deletion_requests`) | `[CREATOR/COUNSEL TO COMPLETE]` | Tracks completion status without retaining unnecessary profile PII |
| Backups / D1 Time Travel | Hosting Provider | `[CREATOR/COUNSEL TO COMPLETE]` | Automatic expiry matching provider backup window |
| Local Device Save & Queue | Player Device (`user://`) | Until user clears data or uninstalls | Controlled locally by player |

## 2. Deletion Workflow (In-App & External Web)
1. **Authentication & Confirmation:** In-app flow uses authenticated `POST /v1/account/delete/request` returning a short-lived confirmation token, followed by `POST /v1/account/delete/confirm`. External web flow (`/delete-account`) supports submitting a deletion request after uninstall using the player's recovery code (without requiring app login).
2. **Immediate Effect:** Tokens are revoked, public leaderboard rows are hidden/removed, and active submissions stop immediately.
3. **Database Erasure:** Profile, runs, level results, queued records, refresh tokens, blocks, and recovery hashes are deleted or irreversibly de-identified (never substituted with mere suspension).
4. **Processor Instruction & Verification:** Notify applicable sub-processors where backups or replicas exist per `[CREATOR/COUNSEL TO COMPLETE]` contract terms.
5. **Deletion Completion Timeframe:** `[CREATOR/COUNSEL TO COMPLETE]`.
6. **Legal Retention Exceptions:** Only narrowly required dispute, fraud, or statutory audit records may remain under restricted access (`[CREATOR/COUNSEL TO COMPLETE]`).
