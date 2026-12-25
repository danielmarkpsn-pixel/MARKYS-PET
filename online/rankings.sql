-- Only for the future opt-in competitive pilot. No player names, IPs or saves.
-- FK cascades when a player's account is deleted.
CREATE TABLE IF NOT EXISTS rank_matches (
  account_id TEXT PRIMARY KEY REFERENCES accounts(public_id) ON DELETE CASCADE,
  match_id TEXT NOT NULL UNIQUE CHECK(length(match_id)=32),
  session_hash TEXT NOT NULL CHECK(length(session_hash)=64),
  season TEXT NOT NULL CHECK(season='pilot-01'),
  game TEXT NOT NULL CHECK(game IN ('stars','memory','runes')),
  public_tag TEXT NOT NULL CHECK(length(public_tag)=16),
  state_json TEXT NOT NULL CHECK(length(CAST(state_json AS BLOB))<=4096),
  step INTEGER NOT NULL CHECK(step BETWEEN 0 AND 24),
  score INTEGER NOT NULL CHECK(score BETWEEN 0 AND 20),
  status INTEGER NOT NULL CHECK(status IN (0,1,2)),
  created_at_ms INTEGER NOT NULL,
  expires_at_ms INTEGER NOT NULL,
  updated_at_ms INTEGER NOT NULL
);
CREATE TABLE IF NOT EXISTS rank_best (
  account_id TEXT NOT NULL REFERENCES accounts(public_id) ON DELETE CASCADE,
  season TEXT NOT NULL CHECK(season='pilot-01'),
  game TEXT NOT NULL CHECK(game IN ('stars','memory','runes')),
  public_tag TEXT NOT NULL CHECK(length(public_tag)=16),
  score INTEGER NOT NULL CHECK(score BETWEEN 1 AND 20),
  PRIMARY KEY(account_id,season,game),
  UNIQUE(season,game,public_tag)
);
CREATE INDEX IF NOT EXISTS rank_board_idx ON rank_best(season,game,score DESC,public_tag);
-- Same statement/transaction: if leaderboard publication fails, the final move
-- fails too rather than leaving a completed match with a missing best score.
CREATE TRIGGER IF NOT EXISTS rank_publish_best
AFTER UPDATE OF status ON rank_matches
WHEN OLD.status=0 AND NEW.status=1 AND NEW.score>0
BEGIN
  INSERT INTO rank_best(account_id,season,game,public_tag,score)
  VALUES(NEW.account_id,NEW.season,NEW.game,NEW.public_tag,NEW.score)
  ON CONFLICT(account_id,season,game) DO UPDATE SET score=excluded.score
  WHERE excluded.score>rank_best.score;
END;
