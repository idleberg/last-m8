import Foundation
import Testing

@testable import LastM8

struct QueueTests {
	private let url = FileManager.default.temporaryDirectory.appending(path: "\(UUID())/queue.json")

	@Test func keepsScrobblesUntilRemovedAcrossReloads() throws {
		let first = Scrobble(
			artist: "Daft Punk", title: "Veridis Quo", startedAt: Date(timeIntervalSince1970: 1_800_000_000))
		let second = Scrobble(
			artist: "Air", title: "La femme d'argent", startedAt: Date(timeIntervalSince1970: 1_800_000_345))
		defer { try? FileManager.default.removeItem(at: url.deletingLastPathComponent()) }

		var queue = Queue(url: url)
		try queue.append(first)
		try queue.append(second)
		try queue.remove([first])

		#expect(Queue(url: url).scrobbles == [second])
	}

	@Test func dropsScrobblesOlderThanFourteenDays() throws {
		let now = Date(timeIntervalSince1970: 1_800_000_000)
		let old = Scrobble(artist: "Daft Punk", title: "Veridis Quo", startedAt: now - 14 * 24 * 60 * 60 - 1)
		let recent = Scrobble(artist: "Air", title: "La femme d'argent", startedAt: now - 14 * 24 * 60 * 60)
		defer { try? FileManager.default.removeItem(at: url.deletingLastPathComponent()) }

		var queue = Queue(url: url)
		try queue.append(old)
		try queue.append(recent)
		try queue.dropExpired(at: now)

		#expect(Queue(url: url).scrobbles == [recent])
	}
}
