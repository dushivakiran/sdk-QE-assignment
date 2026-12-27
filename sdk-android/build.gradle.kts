plugins {
    id("com.android.library") version "8.7.3"
}

android {
    namespace = "com.example.sdk"
    compileSdk = 35

    defaultConfig {
        minSdk = 24
    }

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    testOptions {
        unitTests.all {
            it.useJUnitPlatform()
            it.testLogging {
                showStandardStreams = true   // prints the Gherkin steps as they run
                events("passed", "failed")
            }
        }
    }
}

dependencies {
    // Shared feature files from the test repo, published as a jar.
    testImplementation("com.example.sdk:sdk-tests:1.0.0")

    testImplementation(platform("io.cucumber:cucumber-bom:7.20.1"))
    testImplementation("io.cucumber:cucumber-java")
    testImplementation("io.cucumber:cucumber-junit-platform-engine")

    testImplementation(platform("org.junit:junit-bom:5.11.3"))
    testImplementation("org.junit.platform:junit-platform-suite")
    testImplementation("org.junit.jupiter:junit-jupiter-api")
    testRuntimeOnly("org.junit.platform:junit-platform-launcher")
}
