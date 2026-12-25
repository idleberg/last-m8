# 0018: Sign local builds

**What to build:** When `APPLE_SIGNING_IDENTITY` is set, `mise run build` signs the app with that identity and the hardened runtime, so a rebuilt app doesn't ask for the keychain password again. Without it, builds stay ad-hoc signed as they are today. The identity is set in `mise.local.toml`, which Git ignores, as in Rinse M8 and Band M8. Signing works offline, so local builds carry no secure timestamp and aren't notarized.

**Blocked by:** None (can start immediately)

**Status:** done

- [x] With the identity set, `codesign -dv --verbose=4` on the built app shows the Developer ID authority, the team identifier and the `runtime` flag, and `codesign -d -r-` shows a team-based requirement, not a `cdhash`
- [x] Without the identity, the build still succeeds and is ad-hoc signed
- [x] After one "Always Allow", a rebuilt and relaunched app reads the session key without a keychain prompt
- [x] `mise.local.toml` is ignored by Git, and `AGENTS.md` says what to put in it
