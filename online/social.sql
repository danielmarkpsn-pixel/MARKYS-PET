-- Optional private garden. Apply only to an isolated pilot after authorization.
-- No names, age, pet stats, voice, chat, presence, or real-world contact details.
CREATE TABLE IF NOT EXISTS social_profiles (
 account_id TEXT PRIMARY KEY REFERENCES accounts(public_id) ON DELETE CASCADE,
 public_tag TEXT NOT NULL UNIQUE CHECK(length(public_tag)=16),
 species INTEGER NOT NULL CHECK(species BETWEEN 0 AND 5),
 room INTEGER NOT NULL CHECK(room BETWEEN 0 AND 3)
);
CREATE TABLE IF NOT EXISTS social_invites (
 owner_id TEXT PRIMARY KEY REFERENCES social_profiles(account_id) ON DELETE CASCADE,
 invite_hash TEXT NOT NULL UNIQUE CHECK(length(invite_hash)=64),
 created_at INTEGER NOT NULL,
 expires_at INTEGER NOT NULL
);
CREATE TABLE IF NOT EXISTS social_friends (
 friend_id TEXT PRIMARY KEY CHECK(length(friend_id)=32),
 a TEXT NOT NULL REFERENCES social_profiles(account_id) ON DELETE CASCADE,
 b TEXT NOT NULL REFERENCES social_profiles(account_id) ON DELETE CASCADE,
 inviter_id TEXT NOT NULL,
 CHECK(a<b AND inviter_id IN (a,b)),
 UNIQUE(a,b)
);
CREATE INDEX IF NOT EXISTS social_friends_b ON social_friends(b);
CREATE TABLE IF NOT EXISTS social_blocks (
 block_id TEXT PRIMARY KEY CHECK(length(block_id)=32),
 owner_id TEXT NOT NULL REFERENCES accounts(public_id) ON DELETE CASCADE,
 target_id TEXT NOT NULL REFERENCES accounts(public_id) ON DELETE CASCADE,
 target_tag TEXT NOT NULL CHECK(length(target_tag)=16),
 CHECK(owner_id<>target_id),
 UNIQUE(owner_id,target_id)
);
CREATE INDEX IF NOT EXISTS social_blocks_target ON social_blocks(target_id);
CREATE TABLE IF NOT EXISTS social_gestures (
 friend_id TEXT NOT NULL REFERENCES social_friends(friend_id) ON DELETE CASCADE,
 sender_id TEXT NOT NULL REFERENCES social_profiles(account_id) ON DELETE CASCADE,
 gesture TEXT NOT NULL CHECK(gesture IN ('wave','heart','sparkle')),
 sent_at INTEGER NOT NULL,
 PRIMARY KEY(friend_id,sender_id)
);
-- Acceptance and single-use invite consumption are part of the same write.
CREATE TRIGGER IF NOT EXISTS social_consume_invite
AFTER INSERT ON social_friends
BEGIN
 DELETE FROM social_invites WHERE owner_id=NEW.inviter_id;
END;
-- Blocking removes the relationship and, by cascade, both last gestures.
CREATE TRIGGER IF NOT EXISTS social_block_disconnect
AFTER INSERT ON social_blocks
BEGIN
 DELETE FROM social_friends WHERE (a=NEW.owner_id AND b=NEW.target_id) OR (a=NEW.target_id AND b=NEW.owner_id);
END;
-- When either side ends a friendship, invalidate both currently shared codes.
-- A fresh mutual invite is required to reconnect. No block can be bypassed.
CREATE TRIGGER IF NOT EXISTS social_remove_revoke
AFTER DELETE ON social_friends
BEGIN
 DELETE FROM social_invites WHERE owner_id IN (OLD.a,OLD.b);
END;
