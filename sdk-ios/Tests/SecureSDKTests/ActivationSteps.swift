import SDKTestSpecs
import SecureSDK
import XCTest

/// Step definitions for features/L3/activation_key_generation.feature.
final class ActivationSteps {
    private let keyStore = InMemoryKeyStore()
    private lazy var sdk = SecureSDK(keyStore: keyStore)
    private let steps = Steps()

    init() {
        steps.define("the SDK is not activated") {
            XCTAssertFalse(self.sdk.isActivated)
        }
        steps.define("the app activates the SDK") {
            _ = try self.sdk.activate()
        }
        steps.define("secure storage asked the OS for a non-exportable EC P-256 signing key") {
            let expected = KeySpec(algorithm: "EC", sizeInBits: 256, purpose: "sign", exportable: false)
            XCTAssertEqual(self.keyStore.requests, [.init(alias: SecureStorage.deviceKeyAlias, spec: expected)])
        }
        steps.define("the SDK can read back the device public key") {
            XCTAssertNotNil(self.sdk.secureStorage.deviceKey())
        }
    }

    func run(_ scenario: Scenario) throws {
        try steps.run(scenario)
    }
}
