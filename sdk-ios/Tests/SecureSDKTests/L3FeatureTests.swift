import SDKTestSpecs
import XCTest

/// Runs the shared L3 feature files from the sdk-tests package against this platform's SDK.
final class L3FeatureTests: XCTestCase {

    func testL3Scenarios() throws {
        let scenarios = try FeatureFiles.scenarios(level: "L3", tagged: "@ios")
        XCTAssertFalse(scenarios.isEmpty, "No @ios scenarios found in features/L3")

        for scenario in scenarios {
            try XCTContext.runActivity(named: scenario.name) { _ in
                try ActivationSteps().run(scenario)   // fresh state per scenario
            }
        }
    }
}
