import java.util.Properties
import java.io.FileInputStream

plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

// The release key never lives in the repository. `android/key.properties` is
// ignored by git; CI writes its own copy from secrets (or a throwaway key, to
// prove the signing path works). Without it the release build falls back to
// debug signing so that `flutter run --release` still works on a developer's
// machine — but a store upload must have the real key.
val keystoreProperties = Properties()
val keystorePropertiesFile = rootProject.file("key.properties")
val hasReleaseKeystore = keystorePropertiesFile.exists()
if (hasReleaseKeystore) {
    keystoreProperties.load(FileInputStream(keystorePropertiesFile))
}

android {
    // The permanent identity of the app on Play. Chosen once, never changed:
    // `com.kidsdrawing.kids_drawing` was Flutter's generated placeholder.
    namespace = "com.vozzi.kidsdrawing"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        applicationId = "com.vozzi.kidsdrawing"
        // Pinned: the launcher icon ships raster mipmaps for every
        // density so old launchers never fall back to a blank vector.
        minSdk = 24
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    signingConfigs {
        // Created even when no key.properties exists, so the build script is
        // the same on a laptop and on Play.
        create("release") {
            if (hasReleaseKeystore) {
                keyAlias = keystoreProperties["keyAlias"] as String
                keyPassword = keystoreProperties["keyPassword"] as String
                storeFile = file(keystoreProperties["storeFile"] as String)
                storePassword = keystoreProperties["storePassword"] as String
            }
        }
    }

    buildTypes {
        release {
            signingConfig = if (hasReleaseKeystore) {
                signingConfigs.getByName("release")
            } else {
                // Loud in the build log, harmless on a laptop. A store build
                // must never take this branch: CI fails the run if it does.
                println("WARNING: android/key.properties is missing — release is signed with the DEBUG key and cannot be uploaded.")
                signingConfigs.getByName("debug")
            }
            // Smaller download for a child's phone, and less code to run.
            isMinifyEnabled = true
            isShrinkResources = true
            proguardFiles(
                getDefaultProguardFile("proguard-android-optimize.txt"),
                "proguard-rules.pro",
            )
        }
    }

    // One APK per CPU: a phone installs only the code it can run instead of
    // carrying three architectures. The universal APK is still built for
    // sideloading and for anyone who downloads a single file.
    //
    // Not when building an app bundle: Play does its own per-device splitting,
    // and AGP refuses to combine the two.
    val buildingBundle = gradle.startParameter.taskNames.any {
        it.contains("bundle", ignoreCase = true)
    }
    splits {
        abi {
            isEnable = !buildingBundle
            reset()
            include("armeabi-v7a", "arm64-v8a", "x86_64")
            isUniversalApk = true
        }
    }
}

flutter {
    source = "../.."
}
