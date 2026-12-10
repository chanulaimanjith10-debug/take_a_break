plugins {
    id("com.android.application")

    // Firebase configuration
    id("com.google.gms.google-services")

    // Flutter Gradle plugin
    id("dev.flutter.flutter-gradle-plugin")
}

extensions.configure<com.android.build.api.dsl.ApplicationExtension> {

    namespace = "com.chanula.take_a_break"
    compileSdk = 37
    ndkVersion = flutter.ndkVersion

    // Java and notification configuration
    compileOptions {

        isCoreLibraryDesugaringEnabled = true

        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    // Application configuration
    defaultConfig {

        applicationId = "com.chanula.take_a_break"

        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion

        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    // Release build configuration
    buildTypes {

        release {
            signingConfig = signingConfigs.getByName("debug")
        }
    }
}

// Kotlin configuration
kotlin {

    compilerOptions {

        jvmTarget = org.jetbrains.kotlin.gradle.dsl.JvmTarget.JVM_17
    }
}

// Notification dependencies
dependencies {

    coreLibraryDesugaring(
        "com.android.tools:desugar_jdk_libs:2.1.5"
    )
}

// Flutter configuration
flutter {

    source = "../.."
}