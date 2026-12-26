import Foundation

/// A play sent to Last.fm, stamped with the time it started.
struct Scrobble: Codable, Equatable, Sendable {
	let artist: String
	let title: String
	let startedAt: Date
}

/// Follows the players' notifications: the current track, and its play.
struct PlayTracker: Sendable {
	/// One listen of a track, from the moment it starts.
	private struct Play: Sendable {
		let track: Track
		let duration: TimeInterval?
		let startedAt: Date

		/// Time played up to the last pause, and when it resumed; nil while paused.
		var played: TimeInterval = 0
		var resumedAt: Date?

		var isScrobbled = false

		/// How long it has to play to become due; nil when it's never scrobbled.
		var dueAfter: TimeInterval? {
			guard let artist = track.artist, !artist.isEmpty, let duration, duration > 30 else {
				return nil
			}

			return min(duration / 2, 4 * 60)
		}

		func played(at now: Date) -> TimeInterval {
			played + (resumedAt.map { now.timeIntervalSince($0) } ?? 0)
		}

		mutating func pause(at now: Date) {
			played = played(at: now)
			resumedAt = nil
		}

		mutating func resume(at now: Date) {
			resumedAt = resumedAt ?? now
		}
	}

	/// How far into the track a replay can be by the time Spotify reports it.
	private static let replayPosition: TimeInterval = 5

	/// Players turned off in Settings: their track can be current, but nothing of it goes to Last.fm.
	var offPlayers: Set<Player> = []

	private(set) var currentTrack: CurrentTrack?
	private var play: Play?

	/// When the play becomes due if it keeps playing; nil while paused, once scrobbled, or when it never will be.
	var dueDate: Date? {
		guard let play, !play.isScrobbled, let dueAfter = play.dueAfter, let resumedAt = play.resumedAt else {
			return nil
		}

		return resumedAt + dueAfter - play.played
	}

	/// Hears `report` at `now`; true when it starts a play of a player that's on.
	mutating func hear(_ report: PlayerReport, at now: Date) -> Bool {
		let previous = currentTrack
		currentTrack = CurrentTrack.updated(previous, with: report, offPlayers: offPlayers)

		guard let currentTrack else {
			play = nil

			return false
		}

		guard currentTrack.isPlaying else {
			play?.pause(at: now)

			return false
		}

		// Playing again only counts as a replay once the play was scrobbled; before that it's a duplicate (ADR 0001).
		// Spotify also says where it is, so a seek doesn't count either.
		let isOtherTrack = previous?.player != currentTrack.player || previous?.track != currentTrack.track
		let isReplay =
			report.player == currentTrack.player && previous?.isPlaying == true && play?.isScrobbled == true
			&& (report.position ?? 0) < Self.replayPosition

		if isOtherTrack || isReplay {
			play = Play(track: currentTrack.track, duration: report.duration, startedAt: now, resumedAt: now)

			return !offPlayers.contains(currentTrack.player)
		}

		play?.resume(at: now)

		return false
	}

	/// The play's scrobble, the first time it's asked for once the play is due at `now`. Nil if its player is off then,
	/// which drops it.
	mutating func scrobble(at now: Date) -> Scrobble? {
		guard
			let play, !play.isScrobbled, let dueAfter = play.dueAfter, let artist = play.track.artist,
			play.played(at: now) >= dueAfter
		else {
			return nil
		}

		self.play?.isScrobbled = true

		if let player = currentTrack?.player, offPlayers.contains(player) {
			return nil
		}

		return Scrobble(artist: artist, title: play.track.title, startedAt: play.startedAt)
	}
}

/// Scrobbles not yet accepted by Last.fm, kept as JSON in Application Support so none get lost (ADR 0003).
struct Queue: Sendable {
	static let defaultURL = URL.applicationSupportDirectory.appending(path: "com.idleberg.LastM8/queue.json")

	let url: URL
	private(set) var scrobbles: [Scrobble]

	/// The queue saved at `url`; empty when there's none yet.
	init(url: URL = defaultURL) {
		self.url = url
		scrobbles = (try? JSONDecoder().decode([Scrobble].self, from: Data(contentsOf: url))) ?? []
	}

	mutating func append(_ scrobble: Scrobble) throws {
		scrobbles.append(scrobble)
		try save()
	}

	/// Removes a batch Last.fm accepted.
	mutating func remove(_ batch: [Scrobble]) throws {
		scrobbles.removeAll { batch.contains($0) }
		try save()
	}

	/// Drops scrobbles that started more than 14 days before `now`, since Last.fm rejects them.
	mutating func dropExpired(at now: Date) throws {
		let count = scrobbles.count
		scrobbles.removeAll { $0.startedAt < now - 14 * 24 * 60 * 60 }

		if scrobbles.count != count {
			try save()
		}
	}

	private func save() throws {
		try FileManager.default.createDirectory(at: url.deletingLastPathComponent(), withIntermediateDirectories: true)
		try JSONEncoder().encode(scrobbles).write(to: url, options: .atomic)
	}
}
