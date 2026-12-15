# 0004: Scrobble

**What to build:** Plays that become due are scrobbled, stamped with the time they started. Every scrobble is appended to the queue on disk before it's sent and removed once Last.fm accepts it ([ADR 0003](../adr/0003-scrobble-queue.md)). This ticket sends after each new scrobble; retrying is 0005.

**Blocked by:** 0001 Connect to Last.fm, 0002 Current track

**Status:** ready-for-agent

- [x] A play becomes due once its track is longer than 30 seconds and has played for half its length or 4 minutes, whichever comes first; paused time doesn't count
- [x] Tracks without an artist or duration are never scrobbled
- [x] Pausing and resuming continues the same play; replaying a track starts a new play only once the previous one was scrobbled
- [x] A duplicate Playing notification from Apple Music mid-track doesn't start a new play
- [ ] A due play shows up in your Last.fm history with its start time
- [x] While not connected, scrobbles stay in the queue
- [x] Unit tests cover the play rules with a fake clock
