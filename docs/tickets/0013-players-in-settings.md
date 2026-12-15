# 0013: Players in Settings

**What to build:** Settings gets one toggle each for Apple Music and Spotify. Last M8 ignores a player that's off, as if it weren't running. Pause, by contrast, still shows the current track and keeps Love working. Apple Music's notification is only posted by Music.app, so other players aren't covered by its toggle ([ADR 0001](../adr/0001-player-notifications.md)).

**Blocked by:** 0002 Current track

**Status:** done

- [x] Settings shows a Players section with an Apple Music toggle and a Spotify toggle, both on by default
- [x] While a player is off, its tracks never become the current track, and it sends no now playing or scrobbles
- [x] Turning a player off while it owns the current track clears the track, as when that player quits
- [x] Turning it back on picks up the player's next track change
- [x] The setting survives a relaunch
- [x] The glossary's Player entry says either player can be turned off in Settings
