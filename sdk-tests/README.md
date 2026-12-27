# sdk-tests

Shared, platform-neutral test specs. Not shipped; consumed by `sdk-android` and `sdk-ios`.

```
features/L3/         SDK-level scenarios, run natively by each platform repo
packaging/android/   packages features/ as a jar                (real life: Maven artifact)
packaging/ios/       small Gherkin reader shipped in the Swift package
Package.swift        packages features/ + packaging/ios          (real life: Swift package; must stay at the root)
scripts/             shared CI steps: check-features.sh (sdk-tests CI), check-baseline.sh and
                     record.sh (called by each platform pipeline)
levels.yml           test levels
boundaries.yml       boundaries and the levels that test them
compatibility/       baseline.env (versions under test) and matrix.csv (one row per passed platform run)
```

Tags select where a scenario runs: `@L3`, `@android`, `@ios`.
