import Foundation
import Testing

@testable import LastM8

struct QueueTests {
	@Test func keepsScrobblesUntilRemovedAcrossReloads() throws {
		let url = FileManager.default.temporaryDirectory.appending(path: "\(UUID())/queue.json")
		let first = Scrobble(
			artist: "Daft Punk", title: "Veridis Quo", startedAt: Date(timeIntervalSince1970: 1_800_000_000))
		let second = Scrobble(
			artist: "Air", title: "La femme d'argent", startedAt: Date(timeIntervalSince1970: 1_800_000_345))
		defer { try? FileManager.default.removeItem(at: url.deletingLastPathComponent()) }

		var queue = Queue(url: url)
		try queue.append(first)
		try queue.append(second)
		try queue.remove(first)

		#expect(Queue(url: url).scrobbles == [second])
	}
}
