# 0002: Current track

**What to build:** The menu shows the current track from Apple Music or Spotify, heard through their notifications as [ADR 0001](../adr/0001-player-notifications.md) describes, and "It's oh so quiet" otherwise. Works without being connected.

**Blocked by:** None (can start immediately)

**Status:** done

- [x] Starting a track in Apple Music or Spotify shows "_artist_ – _title_" at the top of the menu
- [x] Pausing keeps the current track; stopping or quitting the player shows "It's oh so quiet"
- [x] Another player only takes over when it starts a different track, or when nothing is playing
- [x] A unit test covers the takeover rule with recorded notification contents, without running either player
