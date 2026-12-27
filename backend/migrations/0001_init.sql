-- JASHU: Tomb of the Eclipse — Season 1 Global Leaderboard Schema (D1 / SQLite)
-- Migration: 0001_init.sql
-- Never store plaintext auth tokens. Store SHA-256 hex digest in token_hash only.

PRAGMA foreign_keys = ON;

CREATE TABLE IF NOT EXISTS players (
    player_id TEXT PRIMARY KEY,
    display_name TEXT NOT NULL CHECK (length(display_name) BETWEEN 3 AND 16),
    normalized_name TEXT NOT NULL UNIQUE,
    token_hash TEXT NOT NULL UNIQUE,
    token_expires_at TEXT NOT NULL,
    registered_at TEXT NOT NULL,
    last_seen TEXT NOT NULL,
    account_status TEXT NOT NULL DEFAULT 'active' CHECK (account_status IN ('active', 'suspended', 'deleted'))
);

CREATE INDEX IF NOT EXISTS idx_players_display_name ON players (normalized_name);
CREATE INDEX IF NOT EXISTS idx_players_status ON players (account_status);

CREATE TABLE IF NOT EXISTS campaign_runs (
    run_id TEXT PRIMARY KEY,
    player_id TEXT NOT NULL,
    game_version TEXT NOT NULL,
    platform TEXT NOT NULL,
    difficulty TEXT NOT NULL CHECK (difficulty IN ('easy', 'medium', 'hard')),
    start_timestamp TEXT NOT NULL,
    last_heartbeat_at TEXT NOT NULL,
    is_paused INTEGER NOT NULL DEFAULT 0 CHECK (is_paused IN (0, 1)),
    paused_at TEXT,
    completion_timestamp TEXT,
    total_active_seconds REAL NOT NULL DEFAULT 0 CHECK (total_active_seconds >= 0),
    server_tracked_seconds REAL NOT NULL DEFAULT 0 CHECK (server_tracked_seconds >= 0),
    levels_started INTEGER NOT NULL DEFAULT 0 CHECK (levels_started BETWEEN 0 AND 16),
    levels_completed INTEGER NOT NULL DEFAULT 0 CHECK (levels_completed BETWEEN 0 AND 16),
    deaths INTEGER NOT NULL DEFAULT 0 CHECK (deaths >= 0),
    retries INTEGER NOT NULL DEFAULT 0 CHECK (retries >= 0),
    shards INTEGER NOT NULL DEFAULT 0 CHECK (shards BETWEEN 0 AND 4),
    completion_status TEXT NOT NULL DEFAULT 'in_progress' CHECK (completion_status IN ('in_progress', 'completed', 'abandoned', 'rejected')),
    verification_status TEXT NOT NULL DEFAULT 'pending' CHECK (verification_status IN ('pending', 'verified', 'unverified', 'offline_synced')),
    FOREIGN KEY (player_id) REFERENCES players (player_id) ON DELETE CASCADE
);

CREATE INDEX IF NOT EXISTS idx_runs_player ON campaign_runs (player_id, start_timestamp DESC);
CREATE INDEX IF NOT EXISTS idx_runs_fastest ON campaign_runs (
    completion_status,
    verification_status,
    levels_completed,
    total_active_seconds ASC,
    completion_timestamp ASC,
    deaths ASC,
    retries ASC
);
CREATE INDEX IF NOT EXISTS idx_runs_first_finishers ON campaign_runs (
    completion_status,
    verification_status,
    levels_completed,
    completion_timestamp ASC
);

CREATE TABLE IF NOT EXISTS level_results (
    result_id TEXT PRIMARY KEY,
    run_id TEXT NOT NULL,
    player_id TEXT NOT NULL,
    level_number INTEGER NOT NULL CHECK (level_number BETWEEN 1 AND 16),
    start_timestamp TEXT NOT NULL,
    last_resume_at TEXT,
    completion_timestamp TEXT,
    active_play_seconds REAL NOT NULL DEFAULT 0 CHECK (active_play_seconds >= 0),
    server_tracked_seconds REAL NOT NULL DEFAULT 0 CHECK (server_tracked_seconds >= 0),
    attempts INTEGER NOT NULL DEFAULT 1 CHECK (attempts >= 1),
    deaths INTEGER NOT NULL DEFAULT 0 CHECK (deaths >= 0),
    retries INTEGER NOT NULL DEFAULT 0 CHECK (retries >= 0),
    shard_collected INTEGER NOT NULL DEFAULT 0 CHECK (shard_collected IN (0, 1)),
    completion_status TEXT NOT NULL DEFAULT 'in_progress' CHECK (completion_status IN ('in_progress', 'completed', 'abandoned')),
    verification_status TEXT NOT NULL DEFAULT 'pending' CHECK (verification_status IN ('pending', 'verified', 'unverified', 'offline_synced')),
    UNIQUE (run_id, level_number),
    FOREIGN KEY (run_id) REFERENCES campaign_runs (run_id) ON DELETE CASCADE,
    FOREIGN KEY (player_id) REFERENCES players (player_id) ON DELETE CASCADE
);

CREATE INDEX IF NOT EXISTS idx_level_results_board ON level_results (
    level_number,
    completion_status,
    verification_status,
    active_play_seconds ASC,
    completion_timestamp ASC
);
CREATE INDEX IF NOT EXISTS idx_level_results_player ON level_results (player_id, level_number);

CREATE TABLE IF NOT EXISTS idempotency_keys (
    scope_key TEXT PRIMARY KEY,
    player_id TEXT,
    endpoint TEXT NOT NULL,
    response_status INTEGER NOT NULL,
    response_body TEXT NOT NULL,
    created_at TEXT NOT NULL
);

CREATE INDEX IF NOT EXISTS idx_idem_created ON idempotency_keys (created_at);

CREATE TABLE IF NOT EXISTS rate_limits (
    bucket_key TEXT PRIMARY KEY,
    window_start_ms INTEGER NOT NULL,
    count INTEGER NOT NULL CHECK (count >= 0)
);
