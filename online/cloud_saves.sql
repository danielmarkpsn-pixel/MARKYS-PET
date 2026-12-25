-- Run only when staging the cloud pilot. D1 enforces foreign keys.
CREATE TABLE IF NOT EXISTS cloud_saves (
  account_id TEXT PRIMARY KEY REFERENCES accounts(public_id) ON DELETE CASCADE,
  revision INTEGER NOT NULL CHECK (revision BETWEEN 1 AND 2147483647),
  archive_json TEXT NOT NULL CHECK(length(CAST(archive_json AS BLOB)) <= 65536),
  digest TEXT NOT NULL CHECK(length(digest)=64),
  updated_at INTEGER NOT NULL
);
