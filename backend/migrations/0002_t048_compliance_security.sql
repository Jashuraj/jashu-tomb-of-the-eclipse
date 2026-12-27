-- JASHU: Tomb of the Eclipse — T-048 Compliance, Auth Rotation, Moderation & User Rights
-- Forward migration: 0002_t048_compliance_security.sql
-- Apply AFTER 0001_init.sql. Do NOT run against production until D1 region is reviewed.

PRAGMA foreign_keys = ON;

ALTER TABLE players ADD COLUMN public_leaderboard_opt_in INTEGER NOT NULL DEFAULT 0 CHECK (public_leaderboard_opt_in IN (0, 1));
ALTER TABLE players ADD COLUMN age_verified_18_plus INTEGER NOT NULL DEFAULT 0 CHECK (age_verified_18_plus IN (0, 1));
ALTER TABLE players ADD COLUMN terms_version TEXT NOT NULL DEFAULT '';
ALTER TABLE players ADD COLUMN privacy_notice_version TEXT NOT NULL DEFAULT '';
ALTER TABLE players ADD COLUMN recovery_hash TEXT;
ALTER TABLE players ADD COLUMN token_version INTEGER NOT NULL DEFAULT 1;
ALTER TABLE players ADD COLUMN suspended_reason TEXT;
ALTER TABLE players ADD COLUMN moderation_note TEXT;
ALTER TABLE players ADD COLUMN updated_at TEXT;

ALTER TABLE campaign_runs ADD COLUMN run_type TEXT NOT NULL DEFAULT 'campaign' CHECK (run_type IN ('campaign', 'standalone'));
ALTER TABLE campaign_runs ADD COLUMN is_interrupted INTEGER NOT NULL DEFAULT 0 CHECK (is_interrupted IN (0, 1));
ALTER TABLE campaign_runs ADD COLUMN interrupt_reason TEXT;

CREATE INDEX IF NOT EXISTS idx_runs_type_verified ON campaign_runs (run_type, completion_status, verification_status, levels_completed);

CREATE TABLE IF NOT EXISTS refresh_tokens (
    token_hash TEXT PRIMARY KEY,
    player_id TEXT NOT NULL,
    family_id TEXT NOT NULL,
    expires_at TEXT NOT NULL,
    used_at TEXT,
    revoked_at TEXT,
    created_at TEXT NOT NULL,
    FOREIGN KEY (player_id) REFERENCES players (player_id) ON DELETE CASCADE
);

CREATE INDEX IF NOT EXISTS idx_refresh_player ON refresh_tokens (player_id);
CREATE INDEX IF NOT EXISTS idx_refresh_family ON refresh_tokens (family_id);

CREATE TABLE IF NOT EXISTS consent_records (
    consent_id TEXT PRIMARY KEY,
    player_id TEXT NOT NULL,
    terms_version TEXT NOT NULL,
    privacy_notice_version TEXT NOT NULL,
    doc_hash TEXT NOT NULL,
    public_leaderboard_consent INTEGER NOT NULL CHECK (public_leaderboard_consent IN (0, 1)),
    age_eligibility TEXT NOT NULL CHECK (age_eligibility IN ('18_plus', 'under_18', 'unknown')),
    locale TEXT NOT NULL DEFAULT 'en',
    app_version TEXT NOT NULL DEFAULT '1.0.0',
    platform TEXT NOT NULL DEFAULT 'unknown',
    source_screen TEXT NOT NULL DEFAULT 'agreement_gate',
    consented_at TEXT NOT NULL,
    withdrawn_at TEXT,
    status TEXT NOT NULL DEFAULT 'active' CHECK (status IN ('active', 'withdrawn')),
    FOREIGN KEY (player_id) REFERENCES players (player_id) ON DELETE CASCADE
);

CREATE INDEX IF NOT EXISTS idx_consent_player ON consent_records (player_id, consented_at DESC);

CREATE TABLE IF NOT EXISTS deletion_requests (
    request_id TEXT PRIMARY KEY,
    player_ref TEXT NOT NULL,
    confirm_token_hash TEXT,
    source TEXT NOT NULL CHECK (source IN ('in_app', 'external_web')),
    status TEXT NOT NULL CHECK (status IN ('pending', 'completed', 'cancelled')),
    requested_at TEXT NOT NULL,
    expires_at TEXT NOT NULL,
    completed_at TEXT,
    reason TEXT
);

CREATE INDEX IF NOT EXISTS idx_del_req_ref ON deletion_requests (player_ref, status);

CREATE TABLE IF NOT EXISTS moderation_reports (
    report_id TEXT PRIMARY KEY,
    reporter_player_id TEXT,
    target_display_name TEXT NOT NULL,
    target_player_id TEXT,
    reason TEXT NOT NULL CHECK (reason IN ('impersonation', 'slur_harassment', 'personal_info', 'other')),
    note TEXT NOT NULL DEFAULT '',
    status TEXT NOT NULL DEFAULT 'open' CHECK (status IN ('open', 'reviewed', 'dismissed', 'actioned')),
    moderator_action TEXT,
    created_at TEXT NOT NULL,
    reviewed_at TEXT
);

CREATE INDEX IF NOT EXISTS idx_mod_reports_status ON moderation_reports (status, created_at DESC);

CREATE TABLE IF NOT EXISTS player_blocks (
    blocker_player_id TEXT NOT NULL,
    blocked_display_name TEXT NOT NULL,
    created_at TEXT NOT NULL,
    PRIMARY KEY (blocker_player_id, blocked_display_name),
    FOREIGN KEY (blocker_player_id) REFERENCES players (player_id) ON DELETE CASCADE
);
