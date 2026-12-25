-- Encantics only. No email, nickname, IP address, progress, voice, or raw secrets.
CREATE TABLE IF NOT EXISTS accounts (
  public_id TEXT PRIMARY KEY CHECK(length(public_id)=32),
  recovery_hash TEXT NOT NULL UNIQUE CHECK(length(recovery_hash)=64),
  session_hash TEXT UNIQUE CHECK(session_hash IS NULL OR length(session_hash)=64),
  session_expires_at INTEGER NOT NULL DEFAULT 0,
  created_at INTEGER NOT NULL
);
