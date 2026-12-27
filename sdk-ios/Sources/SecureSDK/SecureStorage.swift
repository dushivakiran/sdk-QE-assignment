import Foundation
import Security

/// What secure storage asks the platform key store for. The rules live here, once, for every platform.
public struct KeySpec: Equatable {
    public let algorithm: String
    public let sizeInBits: Int
    public let purpose: String
    public let exportable: Bool

    public init(algorithm: String, sizeInBits: Int, purpose: String, exportable: Bool) {
        self.algorithm = algorithm
        self.sizeInBits = sizeInBits
        self.purpose = purpose
        self.exportable = exportable
    }

    /// The device key: EC P-256, for signing, private key never leaves the key store.
    public static let deviceKey = KeySpec(algorithm: "EC", sizeInBits: 256, purpose: "sign", exportable: false)
}

/// The platform key store. Private keys never leave it; only public keys are returned.
public protocol PlatformKeyStore {
    func generateKeyPair(alias: String, spec: KeySpec) throws -> Data
    func publicKey(alias: String) -> Data?
}

/// Secure storage module: owns the SDK's keys.
public final class SecureStorage {
    public static let deviceKeyAlias = "sdk.device.key"
    private let keyStore: PlatformKeyStore

    init(keyStore: PlatformKeyStore) {
        self.keyStore = keyStore
    }

    /// Returns the device public key, generating the key pair once.
    func createDeviceKey() throws -> Data {
        try keyStore.publicKey(alias: Self.deviceKeyAlias) ?? keyStore.generateKeyPair(alias: Self.deviceKeyAlias, spec: .deviceKey)
    }

    public func deviceKey() -> Data? {
        keyStore.publicKey(alias: Self.deviceKeyAlias)
    }
}

/// Production key store, backed by the iOS Keychain. Tested on real devices at L4.
public final class Keychain: PlatformKeyStore {
    public init() {}

    /// Translates the SDK's KeySpec into Keychain terms.
    /// Non-exportable means the private key is created inside the Secure Enclave.
    public func generateKeyPair(alias: String, spec: KeySpec) throws -> Data {
        guard spec.algorithm == "EC", spec.sizeInBits == 256, spec.purpose == "sign" else {
            throw NSError(domain: "SecureSDK", code: 1, userInfo: [NSLocalizedDescriptionKey: "Unsupported key spec \(spec)"])
        }
        var privateKeyAttributes: [String: Any] = [
            kSecAttrIsPermanent as String: true,
            kSecAttrApplicationTag as String: Data(alias.utf8),
        ]
        var attributes: [String: Any] = [
            kSecAttrKeyType as String: kSecAttrKeyTypeECSECPrimeRandom,
            kSecAttrKeySizeInBits as String: spec.sizeInBits,
        ]
        if !spec.exportable {
            attributes[kSecAttrTokenID as String] = kSecAttrTokenIDSecureEnclave
            privateKeyAttributes[kSecAttrAccessControl as String] = SecAccessControlCreateWithFlags(
                nil, kSecAttrAccessibleWhenUnlockedThisDeviceOnly, .privateKeyUsage, nil)!
        }
        attributes[kSecPrivateKeyAttrs as String] = privateKeyAttributes
        var error: Unmanaged<CFError>?
        guard let privateKey = SecKeyCreateRandomKey(attributes as CFDictionary, &error) else {
            throw error!.takeRetainedValue() as Error
        }
        return try export(SecKeyCopyPublicKey(privateKey)!)
    }

    public func publicKey(alias: String) -> Data? {
        let query: [String: Any] = [
            kSecClass as String: kSecClassKey,
            kSecAttrApplicationTag as String: Data(alias.utf8),
            kSecReturnRef as String: true,
        ]
        var item: CFTypeRef?
        guard SecItemCopyMatching(query as CFDictionary, &item) == errSecSuccess,
              let privateKey = item, let publicKey = SecKeyCopyPublicKey(privateKey as! SecKey)
        else { return nil }
        return try? export(publicKey)
    }

    private func export(_ key: SecKey) throws -> Data {
        var error: Unmanaged<CFError>?
        guard let data = SecKeyCopyExternalRepresentation(key, &error) else {
            throw error!.takeRetainedValue() as Error
        }
        return data as Data
    }
}
