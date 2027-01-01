import ServiceManagement
import SwiftUI

struct SettingsView: View {
	@Environment(AppModel.self) private var model
	@State private var launchAtLogin = SMAppService.mainApp.status == .enabled

	/// The system's message when the last change to Launch at login failed.
	@State private var launchAtLoginError: String?
	@State private var confirmingDisconnect = false

	var body: some View {
		Form {
			section("General") {
				Toggle(isOn: $launchAtLogin) {
					Text("Launch at login")
					Text("Start Last M8 when you log in.")
				}
				.onChange(of: launchAtLogin) { _, on in setLaunchAtLogin(on) }

				if let launchAtLoginError {
					FailureLabel(title: "Couldn't change Launch at login.", detail: launchAtLoginError)
				}
			}

			section("Players") {
				Toggle(isOn: isOn(.appleMusic)) {
					Text("Apple Music")
					Text("Scrobble songs played in Apple Music.")
				}

				Toggle(isOn: isOn(.spotify)) {
					Text("Spotify")
					Text("Scrobble songs played in Spotify.")
				}
			}

			section("Last.fm") {
				account

				if let status = model.status {
					FailureLabel(title: status, detail: model.statusDetail ?? "")
				}
			}
		}
		.formStyle(.grouped)
		.toggleStyle(.switch)
		.frame(width: 450)
		.fixedSize()

		// Login items can change in System Settings while Last M8 runs.
		.onReceive(NotificationCenter.default.publisher(for: NSApplication.didBecomeActiveNotification)) { _ in
			let isEnabled = SMAppService.mainApp.status == .enabled

			// A change made there also outdates the failure.
			if isEnabled != launchAtLogin {
				launchAtLogin = isEnabled
				launchAtLoginError = nil
			}
		}
	}

	/// VoiceOver doesn't read a form section's header with its controls, so each row carries the section's name too.
	private func section(_ title: String, @ViewBuilder content: () -> some View) -> some View {
		Section(title) {
			Group(content: content)
				.accessibilityElement(children: .contain)
				.accessibilityLabel(title)
		}
	}

	@ViewBuilder private var account: some View {
		if model.lastFM == nil {
			Text("This build has no Last.fm API key.")
		} else {
			switch model.connection {
			case .disconnected:
				LabeledContent("Not connected") {
					Button("Connect") { model.connect() }
				}
			case .connecting:
				LabeledContent("Approve Last M8 in your browser…") {
					Button("Cancel") { model.cancelConnect() }
				}
			case .connected(let username):
				LabeledContent("Connected as \(username)") {
					Button("Disconnect") { confirmingDisconnect = true }
				}
				.confirmationDialog("Disconnect from Last.fm?", isPresented: $confirmingDisconnect) {
					Button("Disconnect") { model.disconnect() }
				} message: {
					Text("Queued scrobbles wait until you connect again.")
				}
			}
		}
	}

	private func isOn(_ player: Player) -> Binding<Bool> {
		Binding(get: { !model.offPlayers.contains(player) }, set: { model.turn(player, on: $0) })
	}

	private func setLaunchAtLogin(_ on: Bool) {
		let service = SMAppService.mainApp

		guard on != (service.status == .enabled) else {
			return
		}

		do {
			if on {
				try service.register()
			} else {
				try service.unregister()
			}

			launchAtLoginError = nil
		} catch {
			launchAtLoginError = error.localizedDescription
		}

		// Once turned off in System Settings, registering needs the user's approval there again.
		if service.status == .requiresApproval {
			SMAppService.openSystemSettingsLoginItems()
		}

		launchAtLogin = service.status == .enabled
	}
}

/// A failure in Settings: a red warning symbol, what failed, and the system's or Last.fm's message below it.
private struct FailureLabel: View {
	let title: String
	let detail: String

	var body: some View {
		Label {
			VStack(alignment: .leading) {
				Text(title)
				Text(detail).foregroundStyle(.secondary)
			}
		} icon: {
			Image(systemName: "exclamationmark.triangle.fill").foregroundStyle(.red)
		}
	}
}
