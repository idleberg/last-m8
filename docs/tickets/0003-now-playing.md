# 0003: Now playing

**What to build:** When a play starts, Last M8 sends now playing, so the current track shows on your Last.fm profile while it plays.

**Blocked by:** 0001 Connect to Last.fm, 0002 Current track

**Status:** done

- [x] Starting a play while connected shows the track as now playing on last.fm
- [x] Nothing is sent while not connected, or for a track without an artist
- [x] Now playing is never queued; a failure shows in the status line
