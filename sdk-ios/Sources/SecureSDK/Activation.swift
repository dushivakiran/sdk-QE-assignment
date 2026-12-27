import Foundation

public struct ActivationResult {
    public let publicKey: Data
}

/// Activation module: activating the SDK creates the device key through secure storage.
final class Activation {
    private let secureStorage: SecureStorage
    private(set) var isActivated = false

    init(secureStorage: SecureStorage) {
        self.secureStorage = secureStorage
    }

    func activate() throws -> ActivationResult {
        let publicKey = try secureStorage.createDeviceKey()
        isActivated = true
        return ActivationResult(publicKey: publicKey)
    }
}
