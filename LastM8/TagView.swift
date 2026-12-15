import SwiftUI

/// Tag…: adds tags to the track that was current when it was chosen.
struct TagView: View {
	let track: Track

	@Environment(AppModel.self) private var model
	@Environment(\.dismiss) private var dismiss
	@State private var text = ""

	private var tags: [String] { LastFM.tags(text) }

	var body: some View {
		Form {
			Text([track.artist, track.title].compactMap { $0 }.joined(separator: " – "))
			TextField("Tags", text: $text, prompt: Text("Up to 10, separated by commas"))
				.onSubmit(add)

			HStack {
				Spacer()
				Button("Cancel", role: .cancel) { dismiss() }.keyboardShortcut(.cancelAction)
				Button("Add Tags", action: add).keyboardShortcut(.defaultAction).disabled(!canAdd)
			}
		}
		.padding()
		.frame(width: 400)
	}

	/// Last.fm takes up to 10 tags at a time.
	private var canAdd: Bool { (1...10).contains(tags.count) }

	private func add() {
		guard canAdd else {
			return
		}

		model.tag(track, with: tags)
		dismiss()
	}
}
