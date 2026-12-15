import CryptoKit
import Foundation

/// Last.fm's web service, signed with the API key and secret this build ships with.
struct LastFM: Sendable {
	private static let root = URL(string: "https://ws.audioscrobbler.com/2.0/")!

	let apiKey: String
	let secret: String

	/// Reads the key and secret from Info.plist; nil when the build has none.
	init?(bundle: Bundle = .main) {
		guard
			let apiKey = bundle.object(forInfoDictionaryKey: "LastFMAPIKey") as? String, !apiKey.isEmpty,
			let secret = bundle.object(forInfoDictionaryKey: "LastFMSharedSecret") as? String, !secret.isEmpty
		else {
			return nil
		}

		self.apiKey = apiKey
		self.secret = secret
	}

	/// `api_sig`: every parameter as name then value, sorted by name, followed by the secret, MD5 in hex.
	static func signature(_ parameters: [String: String], secret: String) -> String {
		let text = parameters.sorted { $0.key < $1.key }.map { $0.key + $0.value }.joined() + secret

		return Insecure.MD5.hash(data: Data(text.utf8)).map { String(format: "%02x", $0) }.joined()
	}

	/// Tags typed as comma-separated text, trimmed; empty ones dropped, and repeats too, since Last.fm ignores case.
	static func tags(_ text: String) -> [String] {
		var seen = Set<String>()

		return text.split(separator: ",")
			.map { $0.trimmingCharacters(in: .whitespaces) }
			.filter { !$0.isEmpty && seen.insert($0.lowercased()).inserted }
	}

	/// Where you approve a token from `auth.getToken`.
	func authURL(token: String) -> URL {
		URL(string: "https://www.last.fm/api/auth/?api_key=\(apiKey)&token=\(token)")!
	}

	/// A signed POST to `method`, decoding Last.fm's JSON answer or throwing its error.
	func call<T: Decodable & Sendable>(_ method: String, _ parameters: [String: String] = [:]) async throws -> T {
		var parameters = parameters
		parameters["method"] = method
		parameters["api_key"] = apiKey
		parameters["api_sig"] = Self.signature(parameters, secret: secret)
		parameters["format"] = "json"

		var request = URLRequest(url: Self.root)
		request.httpMethod = "POST"
		request.setValue("application/x-www-form-urlencoded", forHTTPHeaderField: "Content-Type")
		request.httpBody = Data(parameters.map { "\($0.key)=\(Self.formEncode($0.value))" }.joined(separator: "&").utf8)
		let (data, response) = try await URLSession.shared.data(for: request)

		if let error = try? JSONDecoder().decode(LastFMError.self, from: data) {
			throw error
		}

		guard (response as? HTTPURLResponse)?.statusCode == 200 else {
			throw URLError(.badServerResponse)
		}

		return try JSONDecoder().decode(T.self, from: data)
	}

	// RFC 3986 unreserved characters, ASCII only; everything else, `+` and `&` included, gets percent-encoded.
	private static let unreserved = CharacterSet(
		charactersIn: "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789-._~")

	private static func formEncode(_ value: String) -> String {
		value.addingPercentEncoding(withAllowedCharacters: unreserved) ?? ""
	}
}

/// An error Last.fm answered with, such as 14 for a token you haven't approved yet.
struct LastFMError: LocalizedError, Decodable {
	static let tokenNotAuthorized = 14

	let code: Int
	let message: String

	var errorDescription: String? { message }

	private enum CodingKeys: String, CodingKey {
		case code = "error"
		case message
	}
}

/// `track.getInfo` asked with a username: just whether they love the track.
struct TrackInfoResponse: Decodable, Sendable {
	private struct Info: Decodable, Sendable {
		let userloved: String
	}

	private let track: Info

	var isLoved: Bool { track.userloved == "1" }
}

/// An answer Last M8 only needs to have succeeded.
struct IgnoredResponse: Decodable, Sendable {}

struct TokenResponse: Decodable, Sendable {
	let token: String
}

struct SessionResponse: Decodable, Sendable {
	struct Session: Decodable, Sendable {
		let name: String
		let key: String
	}

	let session: Session
}
