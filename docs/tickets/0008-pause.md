# 0008: Pause

**What to build:** Pause Scrobbling in the menu: while checked, Last M8 sends neither now playing nor scrobbles, and the menu bar icon dims.

**Blocked by:** 0003 Now playing, 0004 Scrobble

**Status:** done

- [x] While paused, no now playing or scrobble is sent
- [x] Plays that become due while paused are dropped, not queued
- [x] Scrobbles queued before pausing wait until it ends
- [x] Love and Tag still work while paused, since you choose them yourself
- [x] The menu bar icon dims while paused
- [x] Pause survives a relaunch
