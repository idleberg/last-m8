# 0017: Sign and notarize releases

**What to build:** Both release zips contain an app that is signed with the Developer ID certificate, notarized and stapled, so it opens without Gatekeeper's warning. After one "Always Allow", updating no longer asks for the keychain password: an ad-hoc signature changes with every build, while a Developer ID signature stays the same.

In Rinse M8 and Band M8, Tauri does this work. Here the workflow does it with Apple's own tools: it imports the certificate into a temporary keychain, signs the built app with the hardened runtime, notarizes it, staples the ticket and then zips the app. The app is signed after the build rather than through Xcode's signing settings, because a plain Xcode build adds the `get-task-allow` entitlement, which notarization rejects. There is no entitlements file unless notarizing or launching the app shows that one is needed.

**Blocked by:** 0015 Signing secrets, 0016 Release dry run

**Status:** ready-for-agent

- [x] In a dry run, both builds log notarization as accepted and staple the app
- [x] The run fails with a clear message when a signing secret is missing, and when Apple rejects the app
- [x] `spctl -a -vv` on the app from each zip reports `source=Notarized Developer ID`, and `xcrun stapler validate` succeeds
- [x] The signed app launches, connects to Last.fm and follows the current track
- [x] The readme no longer says the app isn't notarized or needs right-click → Open
