pluginManagement {
    repositories {
        google()
        mavenCentral()
        gradlePluginPortal()
    }
}

dependencyResolutionManagement {
    repositories {
        google()
        mavenCentral()
    }
}

rootProject.name = "sdk-android"

// Demo only: builds sdk-tests from the sibling folder and uses it in place of the published jar.
// Real life: remove this line; com.example.sdk:sdk-tests then resolves from Maven.
includeBuild("../sdk-tests/packaging/android")
