# 0001: Connect to Last.fm

**What to build:** Connect to Last.fm through the browser, from the menu or from Settings, as [ADR 0002](../adr/0002-browser-sign-in.md) describes. While you aren't connected, the menu tells you what to do instead of what's wrong.

**Blocked by:** None (can start immediately)

**Status:** done

- [x] While not connected, the menu shows an enabled Connect to Last.fm… item where the status line would be; choosing it starts Connect
- [x] Settings shows a Connect to Last.fm button when not connected; "Approve Last M8 in your browser…" and Cancel while connecting; "Connected as _username_" and Disconnect when connected
- [x] A build without an API key says "This build has no Last.fm API key." in Settings and offers no button
- [x] Approving Last M8 on last.fm connects it, with no further step in the app
- [x] The session key is kept in the Keychain and survives a relaunch
- [x] Disconnect forgets the key, and the menu shows Connect to Last.fm… again
- [x] Failures show in the status line ([ADR 0004](../adr/0004-status-line.md)), which clears on the next success
- [x] A unit test covers signing a Last.fm request
