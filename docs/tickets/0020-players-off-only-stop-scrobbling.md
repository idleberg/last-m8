# 0020: Player toggles only stop scrobbling

**What to build:** Turning a player off in Settings only stops scrobbling it. Its current track still shows in the menu and works with Love and Tag…, but Last M8 sends neither now playing nor scrobbles for it, as with Pause. Last M8 follows one track at a time, so a player that's on wins over one that's off: an off player's track is only current when no player that's on is playing. This revises 0013, where an off player was ignored altogether.

**Blocked by:** None (can start immediately)

**Status:** done

- [x] The track of a player that's off shows in the menu when no player that's on is playing
- [x] Love and Tag… work on it
- [x] It sends no now playing, and a play that becomes due while its player is off is dropped
- [x] It never takes over from a playing player that's on, and a player that's on starting a track always takes over from it, even on the same track
- [x] Turning a player off keeps its current track in the menu
- [x] Turning it back on before the play is due still scrobbles it
- [x] Scrobbles already queued are sent either way
- [x] The glossary's Player and Current track entries say so
