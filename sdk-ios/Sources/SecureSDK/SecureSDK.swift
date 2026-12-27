import Foundation

/// Public entry point of the SDK.
public final class SecureSDK {
    public static let version = "1.0.0"

    public let secureStorage: SecureStorage
    private let activation: Activation

    public init(keyStore: PlatformKeyStore = Keychain()) {
        secureStorage = SecureStorage(keyStore: keyStore)
        activation = Activation(secureStorage: secureStorage)
    }

    public var isActivated: Bool { activation.isActivated }

    public func activate() throws -> ActivationResult { try activation.activate() }
}
