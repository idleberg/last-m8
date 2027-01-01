# Last M8

A macOS menu bar app that scrobbles what Apple Music and Spotify play to Last.fm, and lets you love, tag and pause from the menu. It is not a Last.fm browser: no charts, recent tracks or profile.

## Language

### Listening

**Player**:
A music app Last M8 listens to: Apple Music or Spotify. Each posts a notification when its track or play state changes. Either can be turned off in Settings, which only stops scrobbling it: its track can still be the current track, and Love and Tag… work on it, but neither now playing nor scrobbles are sent for it.
_Avoid_: Source, app, client

**Current track**:
The track of the player that most recently reported starting one. Shown at the top of the menu with its player's icon and whether it's playing or paused, and what Love and Tag… act on. Clicking it there opens its player. Another player only takes over when it starts a different track, or when nothing is playing. A player that's on wins over one that's off: it takes over on starting any track, and an off player's track is only current when no player that's on is playing.
_Avoid_: Now playing (that's the Last.fm call), active track, song

**Play**:
One listen of a track, from the moment it starts. Pausing and resuming continues the same play; replaying a track starts a new one once the previous play was scrobbled.
_Avoid_: Listen, playback, session

### Last.fm

**Scrobble**:
A play sent to Last.fm, stamped with the time it started. A play becomes due once its track is longer than 30 seconds and has played for half its length or 4 minutes, whichever comes first; paused time doesn't count. Tracks without an artist or duration are never scrobbled.
_Avoid_: Submission, log, record

**Now playing**:
The Last.fm call that shows the current track on your profile while it plays. Sent when a play starts; never queued.
_Avoid_: Currently playing, live

**Queue**:
Scrobbles not yet accepted by Last.fm, kept in a JSON file in Application Support so none get lost offline. Sent in batches of up to 50; scrobbles older than 14 days are dropped, since Last.fm rejects them.
_Avoid_: Cache, backlog, buffer

**Love**:
Last.fm's favourite mark on a track. A toggle in the menu, checked when the current track is loved.
_Avoid_: Like, favourite, heart

**Tag**:
A free-text label added to the current track on Last.fm. Tag… only adds tags; it never shows or removes existing ones.
_Avoid_: Label, genre, keyword

**Pause**:
Pause Scrobbling: while checked, neither scrobbles nor now playing go to Last.fm, and the menu bar icon dims. Plays that become due while paused are dropped; queued scrobbles wait. Love and Tag still work. Survives a relaunch.
_Avoid_: Stop, mute, disable

**Connect**:
Signing in to Last.fm through the browser, from the menu or Settings. It gives Last M8 a session key, kept in the Keychain; your password never passes through the app. Disconnect forgets the key.
_Avoid_: Log in, sign in, authenticate

### Menu

**Status line**:
The disabled line under the current track that says what's wrong: a queue that won't send, or an action that failed. While not connected, an enabled Connect to Last.fm… item takes its place. It clears on the next success. Last M8's version of the M8 error bar; failures never show as alerts or system notifications. The one exception to the status line is a failed change to Launch at login, which shows under its switch in Settings.
_Avoid_: Error bar, banner, toast
