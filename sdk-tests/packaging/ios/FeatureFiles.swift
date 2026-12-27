import Foundation

/// A scenario read from a shared .feature file. Background steps are included.
public struct Scenario {
    public let name: String
    public let tags: Set<String>
    public let steps: [String]   // full lines, e.g. "Given the SDK is not activated"
}

public enum FeatureFiles {
    /// Scenarios under features/<level> that carry the given tag, e.g. ("L3", "@ios").
    public static func scenarios(level: String, tagged tag: String) throws -> [Scenario] {
        guard let root = Bundle.module.url(forResource: "features", withExtension: nil) else {
            throw StepError.missingFeatures
        }
        let files = try FileManager.default
            .contentsOfDirectory(at: root.appendingPathComponent(level), includingPropertiesForKeys: nil)
            .filter { $0.pathExtension == "feature" }
            .sorted { $0.path < $1.path }
        return try files
            .flatMap { parse(try String(contentsOf: $0, encoding: .utf8)) }
            .filter { $0.tags.contains(tag) }
    }

    /// Minimal Gherkin reader: tags, Feature, Background, Scenario and steps.
    static func parse(_ text: String) -> [Scenario] {
        var featureTags = Set<String>(), pendingTags = Set<String>()
        var background: [String] = [], inBackground = false
        var current: (name: String, tags: Set<String>, steps: [String])?
        var scenarios: [Scenario] = []

        func close() {
            if let c = current { scenarios.append(Scenario(name: c.name, tags: c.tags, steps: background + c.steps)) }
            current = nil
        }

        for raw in text.components(separatedBy: .newlines) {
            let line = raw.trimmingCharacters(in: .whitespaces)
            if line.isEmpty || line.hasPrefix("#") { continue }
            if line.hasPrefix("@") {
                pendingTags.formUnion(line.split(separator: " ").map(String.init))
            } else if line.hasPrefix("Feature:") {
                featureTags = pendingTags; pendingTags = []
            } else if line.hasPrefix("Background:") {
                inBackground = true
            } else if line.hasPrefix("Scenario:") {
                close()
                inBackground = false
                let name = line.dropFirst("Scenario:".count).trimmingCharacters(in: .whitespaces)
                current = (name, featureTags.union(pendingTags), [])
                pendingTags = []
            } else if Steps.keywords.contains(where: { line.hasPrefix($0) }) {
                if inBackground { background.append(line) } else { current?.steps.append(line) }
            }
        }
        close()
        return scenarios
    }
}

/// Step definitions matched by exact text, like a Cucumber expression without parameters.
public final class Steps {
    static let keywords = ["Given ", "When ", "Then ", "And ", "But "]
    private var definitions: [String: () throws -> Void] = [:]

    public init() {}

    public func define(_ text: String, _ body: @escaping () throws -> Void) {
        definitions[text] = body
    }

    public func run(_ scenario: Scenario) throws {
        print("Scenario: \(scenario.name)")
        for line in scenario.steps {
            let keyword = Steps.keywords.first { line.hasPrefix($0) }!
            let text = String(line.dropFirst(keyword.count))
            guard let body = definitions[text] else { throw StepError.undefined(line) }
            print("  \(line)")
            try body()
        }
    }
}

public enum StepError: Error, CustomStringConvertible {
    case missingFeatures
    case undefined(String)

    public var description: String {
        switch self {
        case .missingFeatures: return "The features folder is missing from the SDKTestSpecs bundle"
        case .undefined(let step): return "No step definition for: \(step)"
        }
    }
}
