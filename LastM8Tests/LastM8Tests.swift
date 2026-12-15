import Testing

@testable import LastM8

struct LastFMTests {
	// Last.fm's scheme: parameters sorted by name, each name followed by its value, then the secret, MD5 in hex.
	@Test func signsRequestWithSortedParametersAndSecret() {
		let parameters = ["token": "yyyyyyyy", "method": "auth.getSession", "api_key": "xxxxxxxx"]

		#expect(LastFM.signature(parameters, secret: "ilovecher") == "50b30c3b138fd7e02ae9d9f4b3e84c30")
	}
}
