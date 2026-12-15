import AppKit
import Observation
import Security

/// App state shared by the menu and Settings.
@MainActor @Observable
final class AppModel: NSObject {
	enum Connection: Equatable {
		case disconnected
		case connecting
		case connected(username: String)
	}

	/// Nil when this build has no Last.fm API key.
	let lastFM = LastFM()

	private(set) var connection = Connection.disconnected

	private var tracker = PlayTracker()

	var currentTrack: CurrentTrack? { tracker.currentTrack }

	/// Love: whether the current track is loved on Last.fm; false until Last.fm says.
	private(set) var isLoved = false

	private var queue = Queue()

	/// The status line, and Last.fm's own message as its tooltip.
	private(set) var status: String?
	private(set) var statusDetail: String?

	private var connectTask: Task<Void, Never>?
	private var dueTask: Task<Void, Never>?
	private var flushTask: Task<Void, Never>?
	private var loveCheckTask: Task<Void, Never>?
	private var retryTask: Task<Void, Never>?

	override init() {
		super.init()

		if let session = Keychain.session() {
			connection = .connected(username: session.username)
		}

		// Delivered immediately: a menu bar app is never active, so AppKit would otherwise hold them back.
		for player in Player.allCases {
			DistributedNotificationCenter.default().addObserver(
				self, selector: #selector(playerChanged), name: player.notification, object: nil,
				suspensionBehavior: .deliverImmediately)
		}

		NSWorkspace.shared.notificationCenter.addObserver(
			self, selector: #selector(applicationQuit), name: NSWorkspace.didTerminateApplicationNotification, object: nil)

		flush()
	}

	/// Connect: fetch a token, open last.fm to approve it, and poll until you have.
	func connect() {
		guard let lastFM else {
			return
		}

		connectTask?.cancel()
		connection = .connecting

		connectTask = Task {
			do {
				let token: TokenResponse = try await lastFM.call("auth.getToken")
				NSWorkspace.shared.open(lastFM.authURL(token: token.token))
				let session = try await Self.waitForApproval(of: token.token, lastFM)
				try Task.checkCancellation()

				try Keychain.save(username: session.name, key: session.key)
				connection = .connected(username: session.name)
				succeeded()
				flush()
				checkLove()
			} catch {
				guard !Task.isCancelled else {
					return
				}

				connection = .disconnected
				report(error, as: "Couldn't connect to Last.fm")
			}
		}
	}

	func cancelConnect() {
		connectTask?.cancel()
		connection = .disconnected
	}

	func disconnect() {
		Keychain.delete()
		connection = .disconnected
		checkLove()
		succeeded()
	}

	/// Loves or unloves the current track; on failure, Love goes back to the track's actual state.
	func love(_ loved: Bool) {
		guard
			let lastFM, case .connected = connection,
			let track = currentTrack?.track, let artist = track.artist, !artist.isEmpty,
			let sessionKey = Keychain.session()?.key
		else {
			return
		}

		// An answer to the check still on its way would be older than this.
		loveCheckTask?.cancel()

		let wasLoved = isLoved
		isLoved = loved

		Task {
			do {
				let _: IgnoredResponse = try await lastFM.call(
					loved ? "track.love" : "track.unlove", ["artist": artist, "track": track.title, "sk": sessionKey])
				succeeded()
			} catch {
				if currentTrack?.track == track {
					isLoved = wasLoved
				}

				report(error, as: loved ? "Couldn't love track" : "Couldn't unlove track")
			}
		}
	}

	/// Puts a failure on the status line.
	func report(_ error: Error, as status: String) {
		self.status = status
		statusDetail = error.localizedDescription
	}

	/// Clears the status line.
	func succeeded() {
		status = nil
		statusDetail = nil
	}

	@objc private func playerChanged(_ notification: Notification) {
		guard
			let player = Player.allCases.first(where: { $0.notification == notification.name }),
			let playerReport = PlayerReport(player, userInfo: notification.userInfo)
		else {
			return
		}

		hear(playerReport)
	}

	/// Hears what a player reports: sends now playing when it starts a play, and waits for the play to become due.
	private func hear(_ report: PlayerReport) {
		// A play due just now still counts, before this report replaces it.
		if let scrobble = tracker.scrobble(at: .now) {
			send(scrobble)
		}

		let previousTrack = currentTrack?.track

		if tracker.hear(report, at: .now), let currentTrack {
			sendNowPlaying(currentTrack.track)
		}

		if currentTrack?.track != previousTrack {
			checkLove()
		}

		dueTask?.cancel()

		guard let dueDate = tracker.dueDate else {
			return
		}

		dueTask = Task {
			// A second late, so rounding never wakes it just before the play is due.
			try? await Task.sleep(for: .seconds(max(0, dueDate.timeIntervalSinceNow + 1)))

			guard !Task.isCancelled, let scrobble = tracker.scrobble(at: .now) else {
				return
			}

			send(scrobble)
		}
	}

	/// Now playing: never queued, since it's stale by the time a retry would go out.
	private func sendNowPlaying(_ track: Track) {
		guard
			let lastFM, case .connected = connection,
			let artist = track.artist, !artist.isEmpty,
			let sessionKey = Keychain.session()?.key
		else {
			return
		}

		Task {
			do {
				let _: IgnoredResponse = try await lastFM.call(
					"track.updateNowPlaying", ["artist": artist, "track": track.title, "sk": sessionKey])
				succeeded()
			} catch {
				report(error, as: "Couldn't send now playing")
			}
		}
	}

	/// Asks Last.fm whether the current track is loved; failures stay off the status line, as it doesn't know every track.
	private func checkLove() {
		loveCheckTask?.cancel()
		isLoved = false

		guard
			let lastFM, case .connected(let username) = connection,
			let track = currentTrack?.track, let artist = track.artist, !artist.isEmpty
		else {
			return
		}

		loveCheckTask = Task {
			let info: TrackInfoResponse? = try? await lastFM.call(
				"track.getInfo", ["artist": artist, "track": track.title, "username": username])

			if let info, !Task.isCancelled {
				isLoved = info.isLoved
			}
		}
	}

	/// Appends the scrobble to the queue, then flushes it; it stays queued until Last.fm accepts it (ADR 0003).
	private func send(_ scrobble: Scrobble) {
		// A failed write still leaves it in the queue in memory, so it's sent anyway.
		do {
			try queue.append(scrobble)
		} catch {
			report(error, as: "Couldn't queue a scrobble")
		}

		flush()
	}

	/// Sends the queue in batches of up to 50, removing each once Last.fm accepts it; on failure, tries again in five minutes.
	private func flush() {
		guard flushTask == nil, let lastFM, case .connected = connection else {
			return
		}

		retryTask?.cancel()

		flushTask = Task {
			defer { flushTask = nil }

			// Scrobbles queued mid-send go out in the next batch.
			while case .connected = connection, let sessionKey = Keychain.session()?.key {
				do {
					try queue.dropExpired(at: .now)
				} catch {
					report(error, as: "Couldn't update the queue")
				}

				let batch = Array(queue.scrobbles.prefix(50))

				guard !batch.isEmpty else {
					return
				}

				do {
					let _: IgnoredResponse = try await lastFM.call("track.scrobble", Self.scrobbleParameters(batch, sessionKey))
				} catch {
					let count = queue.scrobbles.count
					let reason = error is URLError ? ", offline" : ""
					report(error, as: "\(count) \(count == 1 ? "scrobble" : "scrobbles") queued\(reason)")

					retryTask = Task {
						try? await Task.sleep(for: .seconds(5 * 60))

						if !Task.isCancelled {
							flush()
						}
					}

					return
				}

				// Last.fm has it now; a failed write only leaves it in the file, not in the queue in memory.
				do {
					try queue.remove(batch)
					succeeded()
				} catch {
					report(error, as: "Couldn't update the queue")
				}
			}
		}
	}

	private static func scrobbleParameters(_ batch: [Scrobble], _ sessionKey: String) -> [String: String] {
		var parameters = ["sk": sessionKey]

		for (index, scrobble) in batch.enumerated() {
			parameters["artist[\(index)]"] = scrobble.artist
			parameters["track[\(index)]"] = scrobble.title
			parameters["timestamp[\(index)]"] = String(Int(scrobble.startedAt.timeIntervalSince1970))
		}

		return parameters
	}

	/// A player that quits counts as stopped, whether or not it said so.
	@objc private func applicationQuit(_ notification: Notification) {
		let application = notification.userInfo?[NSWorkspace.applicationUserInfoKey] as? NSRunningApplication

		guard let player = application?.bundleIdentifier.flatMap(Player.init(rawValue:)) else {
			return
		}

		hear(PlayerReport(player: player, state: .stopped, track: nil))
	}

	private static func waitForApproval(of token: String, _ lastFM: LastFM) async throws -> SessionResponse.Session {
		while true {
			try await Task.sleep(for: .seconds(3))

			do {
				let response: SessionResponse = try await lastFM.call("auth.getSession", ["token": token])

				return response.session
			} catch let error as LastFMError where error.code == LastFMError.tokenNotAuthorized {
				continue
			}
		}
	}
}

/// An answer Last M8 only needs to have succeeded.
private struct IgnoredResponse: Decodable, Sendable {}

private struct TokenResponse: Decodable, Sendable {
	let token: String
}

private struct SessionResponse: Decodable, Sendable {
	struct Session: Decodable, Sendable {
		let name: String
		let key: String
	}

	let session: Session
}

/// The session key, kept as one generic password whose account is the Last.fm username.
private enum Keychain {
	private static let service = "com.idleberg.LastM8"

	static func session() -> (username: String, key: String)? {
		let query: [CFString: Any] = [
			kSecClass: kSecClassGenericPassword,
			kSecAttrService: service,
			kSecReturnAttributes: true,
			kSecReturnData: true,
			kSecMatchLimit: kSecMatchLimitOne,
		]
		var result: CFTypeRef?

		guard
			SecItemCopyMatching(query as CFDictionary, &result) == errSecSuccess,
			let item = result as? [CFString: Any],
			let username = item[kSecAttrAccount] as? String,
			let data = item[kSecValueData] as? Data,
			let key = String(data: data, encoding: .utf8)
		else {
			return nil
		}

		return (username, key)
	}

	static func save(username: String, key: String) throws {
		delete()

		let item: [CFString: Any] = [
			kSecClass: kSecClassGenericPassword,
			kSecAttrService: service,
			kSecAttrAccount: username,
			kSecValueData: Data(key.utf8),
		]
		let status = SecItemAdd(item as CFDictionary, nil)

		guard status == errSecSuccess else {
			throw NSError(domain: NSOSStatusErrorDomain, code: Int(status))
		}
	}

	static func delete() {
		SecItemDelete([kSecClass: kSecClassGenericPassword, kSecAttrService: service] as CFDictionary)
	}
}
