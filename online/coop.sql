-- Pilot only, after accounts.sql and social.sql. No pet archive or economy data.
-- One match per accepted friendship and mode. Disconnecting removes both matches.
CREATE TABLE IF NOT EXISTS coop_matches(
 friend_id TEXT NOT NULL REFERENCES social_friends(friend_id) ON DELETE CASCADE,
 mode TEXT NOT NULL CHECK(mode IN ('expedition','duel')),
 match_id TEXT NOT NULL UNIQUE CHECK(length(match_id)=32),
 host_id TEXT NOT NULL REFERENCES accounts(public_id) ON DELETE CASCADE,
 guest_id TEXT NOT NULL REFERENCES accounts(public_id) ON DELETE CASCADE,
 season TEXT NOT NULL CHECK(season='luzes-piloto'),
 state_json TEXT NOT NULL CHECK(length(CAST(state_json AS BLOB))<=4096),
 status INTEGER NOT NULL CHECK(status IN (0,1,2,3)),
 step INTEGER NOT NULL CHECK(step BETWEEN 0 AND 8),
 score_total INTEGER NOT NULL CHECK(score_total BETWEEN 0 AND 8),
 expires_at INTEGER NOT NULL,
 updated_at INTEGER NOT NULL,
 PRIMARY KEY(friend_id,mode),
 CHECK(host_id<>guest_id),
 CHECK(score_total<=step),
 CHECK((status=2 AND step=8) OR (status<>2 AND step<8))
);
CREATE INDEX IF NOT EXISTS coop_event_idx ON coop_matches(season,mode,status,score_total);
