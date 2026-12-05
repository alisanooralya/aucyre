plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

// CI restores the stable debug keystore to this exact path. AGP's implicit
// debug signing can ignore it and generate an ephemeral key instead.
val stableDebugKeystore = file(
    System.getenv("DEBUG_KEYSTORE_PATH")
        ?: (System.getProperty("user.home") + "/.android/debug.keystore"),
)

// Injected by the CI workflow when building the release variant.
val releaseKeystorePath = System.getenv("RELEASE_KEYSTORE_PATH")

// Mirrors the workflow's `ABI` input so native plugin libs (e.g. libmpv)
// are packaged only for the selected ABI, not for every ABI in the AAR.
val abiFilter = when (System.getenv("ABI")) {
    "arm64" -> "arm64-v8a"
    "arm32" -> "armeabi-v7a"
    else -> null // universal / local builds keep all ABIs
}

android {
    namespace = "com.alisanooralya.aucyre"
    compileSdk = 37
    ndkVersion = flutter.ndkVersion

    compileOptions {
        isCoreLibraryDesugaringEnabled = true
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        // TODO: Specify your own unique Application ID (https://developer.android.com/studio/build/application-id.html).
        applicationId = "com.alisanooralya.aucyre"
        // You can update the following values to match your application needs.
        // For more information, see: https://flutter.dev/to/review-gradle-config.
        minSdk = 31
        targetSdk = 36

        if (abiFilter != null) {
            ndk {
                // Flutter 3.35+ pre-fills abiFilters with armeabi-v7a,
                // arm64-v8a and x86_64 before this file is evaluated.
                abiFilters.clear()
                abiFilters.add(abiFilter)
            }
        }
        // Uses the version code from pubspec.yaml. When using split APKs, 1000 * ABI_VERSION
        // is added automatically by Flutter. (https://developer.android.com/studio/build/configure-apk-splits#configure-APK-versions)
        // You can force using the value of versionCode by specifying the `-P force-version-code-ignoring-abi=true`
        // flag during build.
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    signingConfigs {
        getByName("debug") {
            // Local PKCS12 debug keystore restored by the workflow.
            if (stableDebugKeystore.exists()) {
                storeFile = stableDebugKeystore
                storeType = "PKCS12"
                storePassword = "android"
                keyAlias = "androiddebugkey"
                keyPassword = "android"
            }
        }

        create("release") {
            if (releaseKeystorePath != null) {
                storeFile = file(releaseKeystorePath)
                storeType = "PKCS12"
                storePassword = System.getenv("RELEASE_KEYSTORE_PASSWORD")
                keyAlias = "aucyre"
                keyPassword = System.getenv("RELEASE_KEYSTORE_PASSWORD")
            }
        }
    }

    buildTypes {
        release {
            // Fall back to debug signing when no release keystore is provided
            // (local builds and fork PRs that cannot read repo secrets).
            signingConfig = signingConfigs.getByName(
                if (releaseKeystorePath != null) "release" else "debug",
            )
            isMinifyEnabled = true
            proguardFiles(
                getDefaultProguardFile("proguard-android-optimize.txt"),
                "proguard-rules.pro",
            )
        }
    }
}

dependencies {
    implementation("com.github.teamnewpipe:NewPipeExtractor:v0.27.1")
    implementation("com.squareup.okhttp3:okhttp:5.5.1")
    implementation("org.jetbrains.kotlinx:kotlinx-coroutines-android:1.11.0")
    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs_nio:2.1.5")
}

kotlin {
    compilerOptions {
        jvmTarget = org.jetbrains.kotlin.gradle.dsl.JvmTarget.JVM_17
    }
}

flutter {
    source = "../.."
}
