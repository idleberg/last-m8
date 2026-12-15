import Foundation
import Security

/// The session key, kept as one generic password whose account is the Last.fm username.
enum Keychain {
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
