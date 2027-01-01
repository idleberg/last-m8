import Testing

@testable import LastM8

/// The takeover rule, fed with the contents of the players' notifications.
struct CurrentTrackTests {
	typealias UserInfo = [AnyHashable: Any]

	// `com.apple.Music.playerInfo`, trimmed to the keys Last M8 reads plus a few it ignores.
	static func music(_ state: String, _ artist: String = "Daft Punk", _ name: String = "Veridis Quo") -> UserInfo {
		[
			"Player State": state, "Artist": artist, "Name": name, "Album": "Discovery", "Total Time": 345_000,
			"PersistentID": 1_234_567_890,
		]
	}

	// `com.spotify.client.PlaybackStateChanged`.
	static func spotify(_ state: String, _ artist: String = "Daft Punk", _ name: String = "Veridis Quo") -> UserInfo {
		[
			"Player State": state, "Artist": artist, "Name": name, "Album": "Discovery", "Duration": 345_000,
			"Track ID": "spotify:track:2LD2gT7gwAurzdQDQtILds", "Playback Position": 0.0,
		]
	}

	static func hear(_ notifications: [(Player, UserInfo)], off: Set<Player> = []) -> CurrentTrack? {
		notifications.reduce(nil) { current, notification in
			guard let report = PlayerReport(notification.0, userInfo: notification.1) else {
				return current
			}

			return CurrentTrack.updated(current, with: report, offPlayers: off)
		}
	}

	@Test func startingTrackMakesItCurrent() {
		let current = Self.hear([(.appleMusic, Self.music("Playing"))])

		#expect(current?.player == .appleMusic)
		#expect(current?.track == Track(artist: "Daft Punk", title: "Veridis Quo"))
	}

	@Test func longTitlesEndInAnEllipsis() {
		#expect("Veridis Quo".shortened(to: 11) == "Veridis Quo")
		#expect("Veridis Quo".shortened(to: 10) == "Veridis Q…")
		#expect("Veridis Quo".shortened(to: 9) == "Veridis…")
	}

	@Test func pausingKeepsTrackAndStoppingClearsIt() {
		let paused = Self.hear([(.spotify, Self.spotify("Playing")), (.spotify, Self.spotify("Paused"))])
		let stopped = Self.hear([(.spotify, Self.spotify("Playing")), (.spotify, Self.spotify("Stopped"))])

		#expect(paused?.track == Track(artist: "Daft Punk", title: "Veridis Quo"))
		#expect(stopped == nil)
	}

	@Test func anotherPlayerTakesOverOnlyWithDifferentTrackOrWhenNothingPlays() {
		let musicPlaying = (Player.appleMusic, Self.music("Playing"))
		let sameTrack = Self.hear([musicPlaying, (.spotify, Self.spotify("Playing"))])
		let differentTrack = Self.hear([musicPlaying, (.spotify, Self.spotify("Playing", "Air", "La femme d'argent"))])
		let afterPause = Self.hear([musicPlaying, (.appleMusic, Self.music("Paused")), (.spotify, Self.spotify("Playing"))])
		let otherStops = Self.hear([musicPlaying, (.spotify, Self.spotify("Stopped"))])

		#expect(sameTrack?.player == .appleMusic)
		#expect(differentTrack?.player == .spotify)
		#expect(differentTrack?.track == Track(artist: "Air", title: "La femme d'argent"))
		#expect(afterPause?.player == .spotify)
		#expect(otherStops?.player == .appleMusic)
	}

	@Test func playerThatIsOnWinsOverOneThatIsOff() {
		let musicPlaying = (Player.appleMusic, Self.music("Playing"))
		let spotifyPlaying = (Player.spotify, Self.spotify("Playing", "Air", "La femme d'argent"))
		let offAlone = Self.hear([spotifyPlaying], off: [.spotify])
		let offAfterPlaying = Self.hear([musicPlaying, spotifyPlaying], off: [.spotify])
		let offAfterPause = Self.hear([musicPlaying, (.appleMusic, Self.music("Paused")), spotifyPlaying], off: [.spotify])
		let onSameTrack = Self.hear([(.spotify, Self.spotify("Playing")), musicPlaying], off: [.spotify])

		#expect(offAlone?.player == .spotify)
		#expect(offAfterPlaying?.player == .appleMusic)
		#expect(offAfterPause?.player == .spotify)
		#expect(onSameTrack?.player == .appleMusic)
	}
}
