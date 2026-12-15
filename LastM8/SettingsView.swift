import ServiceManagement
import SwiftUI

struct SettingsView: View {
	@Environment(AppModel.self) private var model
	@State private var launchAtLogin = SMAppService.mainApp.status == .enabled

	var body: some View {
		Form {
			if model.lastFM == nil {
				Text("This build has no Last.fm API key.")
			} else {
				switch model.connection {
				case .disconnected:
					Button("Connect to Last.fm") { model.connect() }
				case .connecting:
					LabeledContent("Approve Last M8 in your browser…") {
						Button("Cancel") { model.cancelConnect() }
					}
				case .connected(let username):
					LabeledContent("Connected as \(username)") {
						Button("Disconnect") { model.disconnect() }
					}
				}
			}

			Section("Players") {
				Toggle("Apple Music", isOn: isOn(.appleMusic))
				Toggle("Spotify", isOn: isOn(.spotify))
			}

			Toggle("Launch at login", isOn: $launchAtLogin)
				.onChange(of: launchAtLogin) { _, on in setLaunchAtLogin(on) }

			if let status = model.status {
				Text(status)
					.foregroundStyle(.secondary)
					.help(model.statusDetail ?? "")
			}
		}
		.padding()
		.frame(width: 400)

		// Login items can change in System Settings while Last M8 runs.
		.onReceive(NotificationCenter.default.publisher(for: NSApplication.didBecomeActiveNotification)) { _ in
			launchAtLogin = SMAppService.mainApp.status == .enabled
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

			model.succeeded()
		} catch {
			model.report(error, as: "Couldn't change Launch at login.")
		}

		// Once turned off in System Settings, registering needs the user's approval there again.
		if service.status == .requiresApproval {
			SMAppService.openSystemSettingsLoginItems()
		}

		launchAtLogin = service.status == .enabled
	}
}
