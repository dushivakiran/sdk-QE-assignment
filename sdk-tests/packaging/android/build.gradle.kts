// Packages the shared feature files as a jar for the Android repo.
// Real life: published to Maven as com.example.sdk:sdk-tests:<version>.
plugins {
    `java-library`
}

group = "com.example.sdk"
version = "1.0.0"

sourceSets {
    main {
        resources {
            srcDir("../..")
            include("features/**/*.feature")
        }
    }
}
