import ServiceManagement
import SwiftUI

struct SettingsView: View {
	@Environment(AppModel.self) private var model
	@State private var launchAtLogin = SMAppService.mainApp.status == .enabled
	@State private var confirmingDisconnect = false

	var body: some View {
		Grid(alignment: .leadingFirstTextBaseline) {
			GridRow {
				Text("General:").gridColumnAlignment(.trailing).accessibilityHidden(true)

				Toggle("Launch at login", isOn: $launchAtLogin)
					.onChange(of: launchAtLogin) { _, on in setLaunchAtLogin(on) }
			}

			GridRow {
				Text("Players:").accessibilityHidden(true)

				// VoiceOver doesn't link a grid's label column to its controls, so each group carries its own.
				VStack(alignment: .leading) {
					Toggle("Apple Music", isOn: isOn(.appleMusic))
					Toggle("Spotify", isOn: isOn(.spotify))
				}
				.accessibilityElement(children: .contain)
				.accessibilityLabel("Players")
			}

			Divider()

			GridRow {
				Text("Last.fm:").accessibilityHidden(true)

				account
					.accessibilityElement(children: .contain)
					.accessibilityLabel("Last.fm")
			}

			if let status = model.status {
				GridRow {
					Color.clear.gridCellUnsizedAxes([.horizontal, .vertical])

					Text(status)
						.foregroundStyle(.secondary)
						.help(model.statusDetail ?? "")
				}
			}
		}
		.padding()
		.frame(width: 400)

		// Login items can change in System Settings while Last M8 runs.
		.onReceive(NotificationCenter.default.publisher(for: NSApplication.didBecomeActiveNotification)) { _ in
			launchAtLogin = SMAppService.mainApp.status == .enabled
		}
	}

	@ViewBuilder private var account: some View {
		if model.lastFM == nil {
			Text("This build has no Last.fm API key.")
		} else {
			switch model.connection {
			case .disconnected:
				Button("Connect to Last.fm") { model.connect() }
			case .connecting:
				HStack {
					Text("Approve Last M8 in your browser…")
					Button("Cancel") { model.cancelConnect() }
				}
			case .connected(let username):
				HStack {
					Text("Connected as \(username)")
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
