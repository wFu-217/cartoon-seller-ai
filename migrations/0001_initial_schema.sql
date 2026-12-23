-- Cartoon Seller AI: initial D1 schema
-- Apply with Wrangler D1 migrations after the Worker project is configured.
-- This migration creates application tables only; it does not create Cloudflare bindings.

PRAGMA foreign_keys = ON;

CREATE TABLE IF NOT EXISTS users (
  id TEXT PRIMARY KEY,
  identity_provider TEXT NOT NULL,
  identity_subject TEXT NOT NULL,
  email TEXT,
  display_name TEXT,
  account_status TEXT NOT NULL DEFAULT 'active'
    CHECK (account_status IN ('active', 'suspended', 'deletion_pending', 'deleted')),
  created_at TEXT NOT NULL DEFAULT (strftime('%Y-%m-%dT%H:%M:%fZ', 'now')),
  updated_at TEXT NOT NULL DEFAULT (strftime('%Y-%m-%dT%H:%M:%fZ', 'now')),
  UNIQUE (identity_provider, identity_subject)
);

CREATE TABLE IF NOT EXISTS assets (
  id TEXT PRIMARY KEY,
  owner_user_id TEXT NOT NULL,
  purpose TEXT NOT NULL
    CHECK (purpose IN ('source_video', 'source_image', 'source_audio', 'generated_video', 'thumbnail', 'intermediate')),
  storage_provider TEXT NOT NULL DEFAULT 'r2',
  object_key TEXT NOT NULL UNIQUE,
  mime_type TEXT NOT NULL,
  byte_size INTEGER NOT NULL CHECK (byte_size >= 0),
  duration_ms INTEGER CHECK (duration_ms IS NULL OR duration_ms >= 0),
  width INTEGER CHECK (width IS NULL OR width > 0),
  height INTEGER CHECK (height IS NULL OR height > 0),
  frame_rate REAL CHECK (frame_rate IS NULL OR frame_rate > 0),
  checksum_sha256 TEXT,
  asset_status TEXT NOT NULL DEFAULT 'upload_pending'
    CHECK (asset_status IN ('upload_pending', 'ready', 'processing', 'failed', 'deletion_pending', 'deleted')),
  created_at TEXT NOT NULL DEFAULT (strftime('%Y-%m-%dT%H:%M:%fZ', 'now')),
  updated_at TEXT NOT NULL DEFAULT (strftime('%Y-%m-%dT%H:%M:%fZ', 'now')),
  deleted_at TEXT,
  FOREIGN KEY (owner_user_id) REFERENCES users(id) ON DELETE RESTRICT
);

CREATE TABLE IF NOT EXISTS workflow_configs (
  workflow_key TEXT NOT NULL,
  version INTEGER NOT NULL CHECK (version > 0),
  display_name TEXT NOT NULL,
  description TEXT,
  input_schema_json TEXT NOT NULL DEFAULT '{}'
    CHECK (json_valid(input_schema_json)),
  options_schema_json TEXT NOT NULL DEFAULT '{}'
    CHECK (json_valid(options_schema_json)),
  is_enabled INTEGER NOT NULL DEFAULT 0 CHECK (is_enabled IN (0, 1)),
  created_at TEXT NOT NULL DEFAULT (strftime('%Y-%m-%dT%H:%M:%fZ', 'now')),
  updated_at TEXT NOT NULL DEFAULT (strftime('%Y-%m-%dT%H:%M:%fZ', 'now')),
  PRIMARY KEY (workflow_key, version)
);

CREATE TABLE IF NOT EXISTS jobs (
  id TEXT PRIMARY KEY,
  owner_user_id TEXT NOT NULL,
  workflow_key TEXT NOT NULL,
  workflow_version INTEGER NOT NULL,
  status TEXT NOT NULL DEFAULT 'queued'
    CHECK (status IN ('queued', 'processing', 'succeeded', 'failed', 'cancel_requested', 'cancelled', 'needs_attention')),
  current_stage TEXT,
  progress_percent INTEGER NOT NULL DEFAULT 0
    CHECK (progress_percent >= 0 AND progress_percent <= 100),
  options_json TEXT NOT NULL DEFAULT '{}'
    CHECK (json_valid(options_json)),
  input_asset_ids_json TEXT NOT NULL
    CHECK (json_valid(input_asset_ids_json) AND json_type(input_asset_ids_json) = 'array'),
  output_asset_ids_json TEXT NOT NULL DEFAULT '[]'
    CHECK (json_valid(output_asset_ids_json) AND json_type(output_asset_ids_json) = 'array'),
  retry_count INTEGER NOT NULL DEFAULT 0 CHECK (retry_count >= 0),
  idempotency_key TEXT,
  error_code TEXT,
  error_message_safe TEXT,
  created_at TEXT NOT NULL DEFAULT (strftime('%Y-%m-%dT%H:%M:%fZ', 'now')),
  started_at TEXT,
  completed_at TEXT,
  updated_at TEXT NOT NULL DEFAULT (strftime('%Y-%m-%dT%H:%M:%fZ', 'now')),
  FOREIGN KEY (owner_user_id) REFERENCES users(id) ON DELETE RESTRICT,
  FOREIGN KEY (workflow_key, workflow_version)
    REFERENCES workflow_configs(workflow_key, version) ON DELETE RESTRICT,
  UNIQUE (owner_user_id, idempotency_key)
);

CREATE TABLE IF NOT EXISTS usage_ledger (
  id TEXT PRIMARY KEY,
  owner_user_id TEXT NOT NULL,
  job_id TEXT,
  event_type TEXT NOT NULL
    CHECK (event_type IN ('reserve', 'consume', 'release', 'refund', 'adjustment')),
  quantity REAL NOT NULL CHECK (event_type = 'adjustment' OR quantity >= 0),
  unit TEXT NOT NULL,
  policy_version TEXT NOT NULL,
  idempotency_key TEXT NOT NULL UNIQUE,
  note TEXT,
  created_at TEXT NOT NULL DEFAULT (strftime('%Y-%m-%dT%H:%M:%fZ', 'now')),
  FOREIGN KEY (owner_user_id) REFERENCES users(id) ON DELETE RESTRICT,
  FOREIGN KEY (job_id) REFERENCES jobs(id) ON DELETE RESTRICT
);

CREATE TABLE IF NOT EXISTS admin_audit_logs (
  id TEXT PRIMARY KEY,
  actor_user_id TEXT,
  action TEXT NOT NULL,
  target_type TEXT NOT NULL,
  target_id TEXT,
  reason TEXT,
  request_id TEXT,
  metadata_json TEXT NOT NULL DEFAULT '{}'
    CHECK (json_valid(metadata_json)),
  created_at TEXT NOT NULL DEFAULT (strftime('%Y-%m-%dT%H:%M:%fZ', 'now')),
  FOREIGN KEY (actor_user_id) REFERENCES users(id) ON DELETE SET NULL
);

CREATE INDEX IF NOT EXISTS idx_assets_owner_created
  ON assets(owner_user_id, created_at DESC);
CREATE INDEX IF NOT EXISTS idx_assets_owner_status
  ON assets(owner_user_id, asset_status);
CREATE INDEX IF NOT EXISTS idx_jobs_owner_created
  ON jobs(owner_user_id, created_at DESC);
CREATE INDEX IF NOT EXISTS idx_jobs_status_created
  ON jobs(status, created_at);
CREATE INDEX IF NOT EXISTS idx_jobs_owner_status
  ON jobs(owner_user_id, status);
CREATE INDEX IF NOT EXISTS idx_usage_owner_created
  ON usage_ledger(owner_user_id, created_at DESC);
CREATE INDEX IF NOT EXISTS idx_usage_job
  ON usage_ledger(job_id);
CREATE INDEX IF NOT EXISTS idx_admin_audit_created
  ON admin_audit_logs(created_at DESC);
CREATE INDEX IF NOT EXISTS idx_admin_audit_target
  ON admin_audit_logs(target_type, target_id);

-- Seed the first workflow as disabled. Enable it only after a worker implementation
-- and an explicit test pass exist.
INSERT OR IGNORE INTO workflow_configs (
  workflow_key,
  version,
  display_name,
  description,
  input_schema_json,
  options_schema_json,
  is_enabled
) VALUES (
  'person_cartoonization',
  1,
  '真人带货视频人物卡通化',
  'MVP workflow: stylize the presenter while preserving the original product, background, and audio.',
  '{"required":["source_video"],"max_duration_seconds":15,"preferred_aspect_ratio":"9:16","preferred_width":720,"preferred_height":1280}',
  '{"style":"3d_cartoon","preserve_original_audio":true,"preserve_original_background":true,"protect_product_pixels":true}',
  0
);
