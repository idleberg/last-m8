import SwiftUI

@main
struct LastM8App: App {
	@State private var model = AppModel()

	var body: some Scene {
		MenuBarExtra {
			MenuContent().environment(model)
		} label: {
			Image(nsImage: model.isPaused ? Self.dimmedIcon : NSImage(resource: .menuBarIcon))
				.accessibilityLabel(model.isPaused ? "Last M8, paused" : "Last M8")
		}

		Settings {
			SettingsView().environment(model)
		}

		// One window per track, so tags go to the track Tag… was chosen for even if another starts meanwhile.
		WindowGroup("Tag", id: "tag", for: Track.self) { $track in
			if let track {
				TagView(track: track).environment(model)
			}
		}
		.windowResizability(.contentSize)
		.defaultLaunchBehavior(.suppressed)
		.restorationBehavior(.disabled)
	}

	/// The menu bar icon at 40% strength, for Pause; drawn into the image, since the menu bar shows the label as a template image.
	private static let dimmedIcon: NSImage = {
		let icon = NSImage(resource: .menuBarIcon)

		let dimmed = NSImage(size: icon.size, flipped: false) { rect in
			icon.draw(in: rect, from: .zero, operation: .sourceOver, fraction: 0.4)

			return true
		}

		dimmed.isTemplate = true

		return dimmed
	}()
}

private struct MenuContent: View {
	@Environment(AppModel.self) private var model
	@Environment(\.openSettings) private var openSettings
	@Environment(\.openWindow) private var openWindow

	var body: some View {
		if let current = model.currentTrack {
			let title = [current.track.artist, current.track.title].compactMap { $0 }.joined(separator: " – ")

			// Since macOS 27, menus hide an item's picture unless it's in a Label that asks for title and icon.
			Button {
				if let url = current.player.applicationURL {
					NSWorkspace.shared.open(url)
				}
			} label: {
				Label {
					Text(title.shortened(to: 50))
				} icon: {
					if let icon = current.player.icon {
						Image(nsImage: icon)
					}
				}

				Text("\(current.isPlaying ? "Playing" : "Paused") in \(current.player.name)")
			}
			.labelStyle(.titleAndIcon)
		} else {
			QuietText()
		}

		// The status line; while not connected, Connect takes its place.
		if model.lastFM == nil {
			Text("This build has no Last.fm API key.")
		} else if case .connected = model.connection {
			if let status = model.status {
				Text(status).help(model.statusDetail ?? "")
			}
		} else {
			Button("Connect to Last.fm…") { model.connect() }
		}

		Divider()

		Toggle("Love", isOn: Binding(get: { model.isLoved }, set: { model.love($0) })).disabled(!canLoveOrTag)

		Button("Tag…") {
			guard let track = model.currentTrack?.track else {
				return
			}

			openWindow(id: "tag", value: track)
			bringToFront()
		}
		.disabled(!canLoveOrTag)

		Divider()

		Toggle("Pause Scrobbling", isOn: Binding(get: { model.isPaused }, set: { model.pause($0) }))

		Divider()

		// Last.fm usernames are letters, digits, - and _, so they need no escaping.
		if case .connected(let username) = model.connection {
			Link("Open Profile", destination: URL(string: "https://www.last.fm/user/\(username)")!)
		}

		Button("Settings…") {
			openSettings()
			bringToFront()
		}
		.keyboardShortcut(",")

		Button("Quit Last M8") { NSApp.terminate(nil) }.keyboardShortcut("q")
	}

	/// A menu bar app isn't active, so its windows open behind other apps' windows. The newer `activate()` only asks the
	/// frontmost app to step aside, which it mostly doesn't; the deprecated call still takes over, after the menu has closed.
	private func bringToFront() {
		Task { NSApp.activate(ignoringOtherApps: true) }
	}

	/// Love and Tag… need a connection and a current track; Last.fm can't love or tag one without an artist.
	private var canLoveOrTag: Bool {
		guard case .connected = model.connection, let artist = model.currentTrack?.track.artist else {
			return false
		}

		return !artist.isEmpty
	}
}

extension String {
	/// At most `length` characters, ending in an ellipsis if there were more; menus grow as wide as their longest item.
	func shortened(to length: Int) -> String {
		count <= length ? self : prefix(length - 1).trimmingCharacters(in: .whitespaces) + "…"
	}
}

extension Player {
	/// Where the player is installed.
	fileprivate var applicationURL: URL? { NSWorkspace.shared.urlForApplication(withBundleIdentifier: rawValue) }

	/// The player's own icon, 32 points wide as `NSWorkspace` returns it.
	fileprivate var icon: NSImage? { applicationURL.map { NSWorkspace.shared.icon(forFile: $0.path) } }
}

/// Shown while nothing plays; a new one each time, since leaving and coming back resets its state.
private struct QuietText: View {
	@State private var text = ["In a silent way", "It's oh so quiet", "Quiet Dawn", "Surrounding Silence"]
		.randomElement()!

	var body: some View {
		Text(text)
	}
}
