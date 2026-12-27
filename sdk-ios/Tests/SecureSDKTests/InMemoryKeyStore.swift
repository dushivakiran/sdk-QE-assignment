import CryptoKit
import Foundation
import SecureSDK

/// L3 stand-in for the iOS Keychain, which needs a signed app on a device. Real keys, kept in memory.
/// It also records every request, so a test can check what the SDK asked the OS for.
final class InMemoryKeyStore: PlatformKeyStore {
    /// One call to generateKeyPair, as the OS would have received it.
    struct Request: Equatable {
        let alias: String
        let spec: KeySpec
    }

    private var keys: [String: P256.Signing.PrivateKey] = [:]
    private(set) var requests: [Request] = []

    func generateKeyPair(alias: String, spec: KeySpec) throws -> Data {
        requests.append(Request(alias: alias, spec: spec))
        let key = P256.Signing.PrivateKey()
        keys[alias] = key
        return key.publicKey.x963Representation
    }

    func publicKey(alias: String) -> Data? {
        keys[alias]?.publicKey.x963Representation
    }
}
