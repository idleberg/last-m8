import Foundation
import Testing

@testable import LastM8

struct LastFMTests {
	// Last.fm's scheme: parameters sorted by name, each name followed by its value, then the secret, MD5 in hex.
	@Test func signsRequestWithSortedParametersAndSecret() {
		let parameters = ["token": "yyyyyyyy", "method": "auth.getSession", "api_key": "xxxxxxxx"]

		#expect(LastFM.signature(parameters, secret: "ilovecher") == "50b30c3b138fd7e02ae9d9f4b3e84c30")
	}

	// `track.getInfo` with a username, trimmed; Last.fm sends `userloved` as a string.
	@Test func decodesLoveFromTrackInfo() throws {
		let loved = Data(#"{"track":{"name":"Veridis Quo","userplaycount":"12","userloved":"1"}}"#.utf8)
		let unloved = Data(#"{"track":{"name":"Veridis Quo","userplaycount":"0","userloved":"0"}}"#.utf8)

		#expect(try JSONDecoder().decode(TrackInfoResponse.self, from: loved).isLoved)
		#expect(try !JSONDecoder().decode(TrackInfoResponse.self, from: unloved).isLoved)
	}

	// The Tag window's field: comma-separated, so stray spaces, empty entries and repeats don't count toward the 10.
	@Test func readsTagsFromCommaSeparatedText() {
		#expect(LastFM.tags(" french house, electronic,, French House ,") == ["french house", "electronic"])
		#expect(LastFM.tags(" , ").isEmpty)
	}
}
