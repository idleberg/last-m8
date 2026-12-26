import Foundation
import Testing

@testable import LastM8

/// The play rules, fed with recorded notification contents and a fake clock counting seconds from `start`.
struct PlayTrackerTests {
	static let start = Date(timeIntervalSince1970: 1_800_000_000)

	static let veridisQuo = Scrobble(artist: "Daft Punk", title: "Veridis Quo", startedAt: start)

	var tracker = PlayTracker()

	/// Whether the notification starts a play.
	@discardableResult
	mutating func hear(_ player: Player, _ userInfo: CurrentTrackTests.UserInfo, at seconds: TimeInterval) -> Bool {
		tracker.hear(PlayerReport(player, userInfo: userInfo)!, at: Self.start + seconds)
	}

	mutating func scrobble(at seconds: TimeInterval) -> Scrobble? {
		tracker.scrobble(at: Self.start + seconds)
	}

	/// Apple Music's notification with `changes` to its keys, such as another Total Time in milliseconds.
	static func music(_ state: String, _ changes: CurrentTrackTests.UserInfo = [:]) -> CurrentTrackTests.UserInfo {
		CurrentTrackTests.music(state).merging(changes) { $1 }
	}

	/// Whether the last notification starts a play, after hearing the ones before it.
	static func startsPlay(_ notifications: [(Player, CurrentTrackTests.UserInfo)]) -> Bool {
		var tracker = PlayTracker()

		return notifications.map { tracker.hear(PlayerReport($0.0, userInfo: $0.1)!, at: start) }.last ?? false
	}

	@Test func newTrackStartsPlayButResumeAndDuplicateNotificationDoNot() {
		let playing = (Player.appleMusic, Self.music("Playing"))

		#expect(Self.startsPlay([playing]))
		#expect(Self.startsPlay([playing, (.appleMusic, CurrentTrackTests.music("Playing", "Air", "La femme d'argent"))]))
		#expect(Self.startsPlay([playing, (.spotify, CurrentTrackTests.spotify("Playing", "Air", "La femme d'argent"))]))
		#expect(Self.startsPlay([playing, (.appleMusic, Self.music("Stopped")), playing]))
		#expect(!Self.startsPlay([playing, playing]))
		#expect(!Self.startsPlay([playing, (.appleMusic, Self.music("Paused")), playing]))
		#expect(!Self.startsPlay([playing, (.appleMusic, Self.music("Paused"))]))
	}

	@Test mutating func playBecomesDueAfterHalfItsLength() {
		hear(.appleMusic, Self.music("Playing"), at: 0)

		#expect(scrobble(at: 172) == nil)
		#expect(scrobble(at: 173) == Self.veridisQuo)
	}

	@Test mutating func pausedTimeDoesNotCountAndResumingContinuesThePlay() {
		hear(.appleMusic, Self.music("Playing"), at: 0)
		hear(.appleMusic, Self.music("Paused"), at: 100)
		let resumeStartsPlay = hear(.appleMusic, Self.music("Playing"), at: 1000)

		#expect(!resumeStartsPlay)
		#expect(scrobble(at: 1072) == nil)
		#expect(scrobble(at: 1073) == Self.veridisQuo)
	}

	@Test mutating func duplicatePlayingNotificationContinuesThePlay() {
		hear(.appleMusic, Self.music("Playing"), at: 0)
		let duplicateStartsPlay = hear(.appleMusic, Self.music("Playing"), at: 100)

		#expect(!duplicateStartsPlay)
		#expect(scrobble(at: 173) == Self.veridisQuo)
		#expect(scrobble(at: 200) == nil)
	}

	@Test mutating func replayStartsNewPlayOnceThePreviousWasScrobbled() {
		let replay = Scrobble(artist: "Daft Punk", title: "Veridis Quo", startedAt: Self.start + 345)
		hear(.appleMusic, Self.music("Playing"), at: 0)
		_ = scrobble(at: 173)
		let otherPlayerStartsPlay = hear(.spotify, CurrentTrackTests.spotify("Playing"), at: 300)
		let replayStartsPlay = hear(.appleMusic, Self.music("Playing"), at: 345)

		#expect(!otherPlayerStartsPlay)
		#expect(replayStartsPlay)
		#expect(scrobble(at: 517) == nil)
		#expect(scrobble(at: 518) == replay)
	}

	@Test mutating func spotifySeekContinuesThePlayButReplayFromTheStartDoesNot() {
		let spotify = { (position: Double) in
			CurrentTrackTests.spotify("Playing").merging(["Playback Position": position]) { $1 }
		}
		hear(.spotify, spotify(0), at: 0)
		_ = scrobble(at: 173)

		#expect(!hear(.spotify, spotify(200), at: 180))
		#expect(hear(.spotify, spotify(0), at: 345))
	}

	@Test mutating func dueDateMovesWithPausesAndClearsOnceScrobbled() {
		hear(.appleMusic, Self.music("Playing"), at: 0)
		#expect(tracker.dueDate == Self.start + 172.5)

		hear(.appleMusic, Self.music("Paused"), at: 100)
		#expect(tracker.dueDate == nil)

		hear(.appleMusic, Self.music("Playing"), at: 200)
		#expect(tracker.dueDate == Self.start + 272.5)

		_ = scrobble(at: 300)
		#expect(tracker.dueDate == nil)
	}

	@Test mutating func longPlayBecomesDueAfterFourMinutes() {
		hear(.appleMusic, Self.music("Playing", ["Total Time": 1_200_000]), at: 0)

		#expect(scrobble(at: 239) == nil)
		#expect(scrobble(at: 240) == Self.veridisQuo)
	}

	@Test mutating func shortTrackIsNeverScrobbled() {
		hear(.appleMusic, Self.music("Playing", ["Total Time": 30_000]), at: 0)

		#expect(scrobble(at: 30) == nil)
	}

	@Test mutating func trackWithoutArtistOrDurationIsNeverScrobbled() {
		var withoutArtist = Self.music("Playing")
		withoutArtist["Artist"] = nil
		var withoutDuration = Self.music("Playing")
		withoutDuration["Total Time"] = nil

		hear(.appleMusic, withoutArtist, at: 0)
		#expect(scrobble(at: 300) == nil)

		hear(.spotify, Self.music("Playing", ["Artist": ""]), at: 300)
		#expect(scrobble(at: 600) == nil)

		hear(.appleMusic, withoutDuration, at: 600)
		#expect(scrobble(at: 900) == nil)
	}

	@Test mutating func offPlayersTrackIsCurrentButStartsNoPlayToAnnounce() {
		tracker.offPlayers = [.appleMusic]

		#expect(!hear(.appleMusic, Self.music("Playing"), at: 0))
		#expect(tracker.currentTrack?.player == .appleMusic)
	}

	@Test mutating func playDueWhileItsPlayerIsOffIsDropped() {
		hear(.appleMusic, Self.music("Playing"), at: 0)
		tracker.offPlayers = [.appleMusic]

		#expect(scrobble(at: 173) == nil)

		tracker.offPlayers = []

		#expect(scrobble(at: 200) == nil)
	}

	@Test mutating func playerTurnedBackOnBeforeThePlayIsDueStillScrobbles() {
		hear(.appleMusic, Self.music("Playing"), at: 0)
		tracker.offPlayers = [.appleMusic]
		tracker.offPlayers = []

		#expect(scrobble(at: 173) == Self.veridisQuo)
	}

	@Test mutating func playerThatIsOnStartsANewPlayWhenItTakesOverTheSameTrack() {
		tracker.offPlayers = [.spotify]
		hear(.spotify, CurrentTrackTests.spotify("Playing"), at: 0)

		#expect(hear(.appleMusic, Self.music("Playing"), at: 100))
		#expect(scrobble(at: 273)?.startedAt == Self.start + 100)
	}
}
