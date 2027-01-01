import Foundation

/// A music app Last M8 listens to, named by its bundle identifier.
enum Player: String, CaseIterable, Sendable {
	case appleMusic = "com.apple.Music"
	case spotify = "com.spotify.client"

	var name: String {
		switch self {
		case .appleMusic: "Apple Music"
		case .spotify: "Spotify"
		}
	}

	/// The distributed notification it posts on every track or play state change (ADR 0001).
	var notification: Notification.Name {
		switch self {
		case .appleMusic: Notification.Name("com.apple.Music.playerInfo")
		case .spotify: Notification.Name("com.spotify.client.PlaybackStateChanged")
		}
	}
}

struct Track: Codable, Hashable, Sendable {
	let artist: String?
	let title: String
}

/// What one of a player's notifications says.
struct PlayerReport: Sendable {
	enum State: String, Sendable {
		case playing = "Playing"
		case paused = "Paused"
		case stopped = "Stopped"
	}

	let player: Player
	let state: State
	let track: Track?
	var duration: TimeInterval?

	/// Seconds into the track; only Spotify says.
	var position: TimeInterval?
}

extension PlayerReport {
	/// Nil for a play state Last M8 doesn't know.
	init?(_ player: Player, userInfo: [AnyHashable: Any]?) {
		guard let state = (userInfo?["Player State"] as? String).flatMap(State.init) else {
			return nil
		}

		self.player = player
		self.state = state
		track = (userInfo?["Name"] as? String).map { Track(artist: userInfo?["Artist"] as? String, title: $0) }

		// Milliseconds: Apple Music calls it Total Time, Spotify Duration.
		duration = ((userInfo?["Total Time"] ?? userInfo?["Duration"]) as? NSNumber).map { $0.doubleValue / 1000 }
		position = (userInfo?["Playback Position"] as? NSNumber)?.doubleValue
	}
}

/// The current track and the player it came from.
struct CurrentTrack: Equatable, Sendable {
	let player: Player
	let track: Track
	var isPlaying = true

	/// The current track once `report` is heard. Another player only takes over when it starts a different track, or
	/// when nothing is playing. A player that's on wins over one in `offPlayers`, even on the same track.
	static func updated(_ current: Self?, with report: PlayerReport, offPlayers: Set<Player> = []) -> Self? {
		let isOwn = current?.player == report.player

		switch report.state {
		case .stopped:
			return isOwn ? nil : current
		case .paused:
			if isOwn, var paused = current {
				paused.isPlaying = false

				return paused
			}

			return current
		case .playing:
			guard let track = report.track else {
				return current
			}

			if let current, !isOwn, current.isPlaying {
				let isOff = offPlayers.contains(report.player)
				let keepsCurrent = isOff == offPlayers.contains(current.player) ? current.track == track : isOff

				if keepsCurrent {
					return current
				}
			}

			return CurrentTrack(player: report.player, track: track)
		}
	}
}
