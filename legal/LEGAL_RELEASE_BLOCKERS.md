# LEGAL & PRODUCTION RELEASE BLOCKERS

> **OVERALL STATUS: `PUBLIC RELEASE BLOCKED`**
> Do **not** publish *Jashu: Tomb of the Eclipse* publicly with online features enabled until every blocker below is resolved, signed off by counsel where required, and approved by the creator (`user_approved: true`).

## Mandatory Creator / Counsel Inputs (Must Not Be Fabricated)
1. **Publisher Legal Identity:** `[CREATOR/COUNSEL TO COMPLETE]` (legal name, entity/registration number, physical/registered address).
2. **Support & Grievance Contacts:** `[CREATOR/COUNSEL TO COMPLETE]` (support email, grievance/privacy officer name & email, SLA response timeframe).
3. **Owned HTTPS Policy Domain:** `[CREATOR/COUNSEL TO COMPLETE]` hosting `/privacy`, `/terms`, `/community-guidelines`, `/delete-account` without login (mobile-friendly HTML).
4. **Governing Law & Jurisdiction:** `[CREATOR/COUNSEL TO COMPLETE]`.
5. **Cloudflare D1 Production Region:** `[CREATOR/COUNSEL TO COMPLETE]` (`EU`, `FedRAMP`, `US`, or auto — note **no India-only D1 option** exists; fixed at DB creation).
6. **Data Retention & Deletion Timeframes:** `[CREATOR/COUNSEL TO COMPLETE]` for every category in `DATA_RETENTION_AND_DELETION_DRAFT.md`, including backup purge windows.
7. **Target Audience & Age Pathway:** `[CREATOR/COUNSEL TO COMPLETE]` — confirm 18+ online-only release default or fund counsel-approved verifiable parental consent before enabling under-18 online accounts; complete IARC / Play Console / App Store ratings reflecting combat/horror/weapons.
8. **Qualified Legal Review:** India DPDP Act 2023 + Rules 2025 (tracking 13 May 2027 commencement for sections 3-17), Google Play Data Safety & external account-deletion policy, Apple App Store Connect privacy/deletion rules if iOS ships, GDPR/CCPA if targeting EU/US users.

## Technical / Deployment Blockers
9. **Production Cloudflare Worker + D1 Deployment:** **NOT LIVE.** `backend/wrangler.toml` still holds placeholder `database_id`; `OnlineLeaderboardService.api_base_url` is unset in release builds until creator approves region and deploys.
10. **Strict Production CORS Allowlist:** Replace placeholder dev origin with exact owned Web game origin(s) once domain is chosen.
11. **Hardware-Backed Token Vault (Android Keystore / Apple Keychain / Windows DPAPI):** Native plugins are NOT yet linked in this repo. Current build removes plaintext fallback and `OS.get_unique_id()` keying, and **fails closed** (in-memory session / re-auth on platforms without native secure storage).
12. **Physical Android Device Testing & APK Signed Manifest Audit:** Pending connected physical Android device / emulator and release keystore signing config.
13. **Content & Audio Gates:** `T-008` (missing VO clips), `T-014` (real PC/Android playthroughs), `T-016` (audible score/VO audition), and `user_approved: false` remain open.
