# PROCESSOR & DATA FLOW REGISTER (DRAFT)

> **STATUS: DRAFT — NOT COUNSEL-APPROVED — PUBLIC RELEASE BLOCKED.**

## 1. Processors / Sub-Processors
| Processor | Role | Planned Region / Constraints | DPA / Contract Status | Sub-processors Link |
|---|---|---|---|---|
| Cloudflare, Inc. (Workers + D1) | Hosting, HTTPS edge, rate-limit processing, serverless database | Auto creates primary near creating request; supported jurisdiction constraints: `EU`, `FedRAMP`, `US` only (**no India-only D1 option**) — `[CREATOR/COUNSEL TO COMPLETE]` | `[CREATOR/COUNSEL TO COMPLETE]` | `[CREATOR/COUNSEL TO COMPLETE]` |
| GitHub, Inc. | Private source repository / optional public static pages hosting | `[CREATOR/COUNSEL TO COMPLETE]` | `[CREATOR/COUNSEL TO COMPLETE]` | `[CREATOR/COUNSEL TO COMPLETE]` |
| Distribution Stores (Google Play / Apple / Web host) | App distribution & platform billing if ever added | `[CREATOR/COUNSEL TO COMPLETE]` | `[CREATOR/COUNSEL TO COMPLETE]` | `[CREATOR/COUNSEL TO COMPLETE]` |

## 2. Field-Level Data Flow Register
| Field | Source | Purpose | Destination | Processor | Retention | Visibility | Legal Basis / Consent | Deletion Behavior | Necessary? |
|---|---|---|---|---|---|---|---|---|---|
| `display_name`, `normalized_name` | User input (18+ opt-in) | Profile & leaderboard display, uniqueness | Device + D1 `players` | Cloudflare | `[CREATOR/COUNSEL TO COMPLETE]` | Public if opted in | Affirmative opt-in consent | Hidden on opt-out; deleted on account deletion | Yes (online) |
| `player_id` | Server CSPRNG | Pseudonymous relational key | Device + D1 `players` | Cloudflare | `[CREATOR/COUNSEL TO COMPLETE]` | Private (removed from public board rows) | Affirmative opt-in consent | Deleted / de-identified | Yes (online) |
| `token_hash`, `refresh_hash`, `recovery_hash` | Server SHA-256 of CSPRNG tokens | Auth, rotation, uninstall recovery | D1 `players`, `refresh_tokens` | Cloudflare | `[CREATOR/COUNSEL TO COMPLETE]` | Secret (never returned) | Contractual / security | Purged immediately on revoke/deletion | Yes (online) |
| `terms_version`, `privacy_notice_version`, `doc_hash`, UTC timestamp, locale, platform, `public_leaderboard_consent`, source screen | Agreement Gate | Auditable consent proof & re-prompting | Device + D1 `consent_records` | Cloudflare (only if online enabled) | `[CREATOR/COUNSEL TO COMPLETE]` | Private (owner/admin) | Legal compliance / consent proof | De-identified or retained strictly per counsel | Yes |
| `age_eligibility` (`18_plus`, `under_18`, `unknown`) | Agreement Gate | Block ineligible online collection | Device only for non-eligible; boolean eligibility assertion only if 18+ | Device / Cloudflare (flag only, no DOB) | `[CREATOR/COUNSEL TO COMPLETE]` | Private | Child safety compliance | Purged on account deletion | Yes |
| `run_id`, `run_type`, `game_version`, `platform`, `difficulty`, timestamps, active seconds, deaths, retries, shards | Game lifecycle | Server validation, Chronicle, rankings | Device + D1 `campaign_runs`, `level_results` | Cloudflare (only if online opted in & 18+) | `[CREATOR/COUNSEL TO COMPLETE]` | Selected stats public if opted in | Affirmative opt-in consent | Hidden on opt-out; deleted on account deletion | Yes (online) |
| Hashed rate-limit IP key | Edge request metadata | Abuse prevention / HTTP 429 | D1 `rate_limits` | Cloudflare | `[CREATOR/COUNSEL TO COMPLETE]` | Private / transient | Legitimate security interest | TTL purged | Yes |
| Moderation reports (`reason`, `note`, target nickname) | User report action | Abuse review & enforcement | D1 `moderation_reports` | Cloudflare | `[CREATOR/COUNSEL TO COMPLETE]` | Moderator-only | Safety / community standards | Reporter de-identified on deletion per counsel | Yes |
| Local save, coins, upgrades, HUD layout | Gameplay | Offline play | Device `user://` only | None | Until uninstalled / cleared | Device-only | Local gameplay functionality | Local user control | Yes |
