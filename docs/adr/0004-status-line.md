# Failures show in the menu's status line

Like the error bar in the other M8 apps, Last M8 reports failures in one place: a disabled status line under the current track, such as "3 scrobbles queued, offline" or "Couldn't love track", with Last.fm's own message as its tooltip. It clears on the next success. We rejected alerts, which steal focus from whatever you're doing for something that usually fixes itself, and system notifications, which would pile up every time the network drops.

The one exception is Launch at login. A failed change shows under its switch in Settings, not on the status line: it's a setting you're looking at as it fails, and nothing later would succeed to explain or clear it from the menu.
