import SwiftUI

struct SettingsView: View {
	@Environment(AppModel.self) private var model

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

			if let status = model.status {
				Text(status)
					.foregroundStyle(.secondary)
					.help(model.statusDetail ?? "")
			}
		}
		.padding()
		.frame(width: 400)
	}
}
