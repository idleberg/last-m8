# Connecting to Last.fm goes through the browser

Last M8 ships its own Last.fm API key and secret and uses Last.fm's desktop auth: it fetches a token, opens last.fm in the browser for you to approve it, polls `auth.getSession` until you have, and stores the session key in the Keychain. Last M8 never sees your password. We rejected asking for username and password (`auth.getMobileSession`), which trains people to type their password into third-party apps, and asking you for your own API key, which is a chore nobody should need for a scrobbler.

The key and secret come from `Config/Secrets.xcconfig`, which is gitignored and written from repository secrets in the release workflow. They end up readable in the shipped app, as for every open-source desktop scrobbler; Last.fm's model accepts this, since a session still needs your approval.
