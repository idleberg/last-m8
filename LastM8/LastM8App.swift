import SwiftUI

@main
struct LastM8App: App {
	@State private var model = AppModel()

	var body: some Scene {
		MenuBarExtra {
			MenuContent().environment(model)
		} label: {
			Image(.menuBarIcon).accessibilityLabel("Last M8")
		}

		Settings {
			SettingsView().environment(model)
		}
	}
}

private struct MenuContent: View {
	@Environment(AppModel.self) private var model
	@Environment(\.openSettings) private var openSettings

	var body: some View {
		if let track = model.currentTrack?.track {
			Text([track.artist, track.title].compactMap { $0 }.joined(separator: " – "))
		} else {
			Text("Nothing playing")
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

		Toggle("Love", isOn: Binding(get: { model.isLoved }, set: { model.love($0) })).disabled(!canLove)

		Divider()

		Button("Settings…") {
			// A menu bar app isn't active, so Settings would open behind other windows.
			NSApp.activate()
			openSettings()
		}
		.keyboardShortcut(",")

		Button("Quit Last M8") { NSApp.terminate(nil) }.keyboardShortcut("q")
	}

	/// Love needs a connection and a current track; Last.fm can't love one without an artist.
	private var canLove: Bool {
		guard case .connected = model.connection, let artist = model.currentTrack?.track.artist else {
			return false
		}

		return !artist.isEmpty
	}
}
