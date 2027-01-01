# 0021: Current track entry

**What to build:** The current track at the top of the menu becomes an entry with its player's icon, its title in normal style and its play state in muted text below. Clicking the entry opens the player.

**Blocked by:** 0002 Current track

**Status:** done

A prototype compared three entries in a real menu: "_artist_ – _title_" with the play state below (A), the title alone with artist and play state below (B), and A with Love and Tag… in a submenu (C). A won. Showing the album's artwork from Last.fm instead of the icon was considered and dropped.

- [x] The entry shows "_artist_ – _title_", with "Playing in _player_" or "Paused in _player_" below
- [x] A title longer than 50 characters ends in an ellipsis
- [x] It shows the icon of the player the track came from, taken from the installed app
- [x] Clicking it opens that player
- [x] With nothing playing, the menu shows a quiet line as before
