plugins {
    id("com.android.application")
    id("kotlin-android")
    // Flutter Gradle Plugin MUST be applied last
    id("dev.flutter.flutter-gradle-plugin")
}

android {
    namespace = "com.example.yateem_app"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    kotlinOptions {
        jvmTarget = JavaVersion.VERSION_17.toString()
    }

    defaultConfig {
        applicationId = "com.example.yateem_app"
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    buildTypes {
        release {
            // DEBUG signing is fine for testing APK builds
            signingConfig = signingConfigs.getByName("debug")

            // DO NOT disable minify – R8 must run
            isMinifyEnabled = true
            isShrinkResources = true
            proguardFiles(
                getDefaultProguardFile("proguard-android-optimize.txt"),
                "proguard-rules.pro"
            )
        }
    }
}

dependencies {
    // Core ML Kit text recognition
    implementation("com.google.mlkit:text-recognition:16.0.0")

    // Language-specific modules REQUIRED by google_mlkit_text_recognition
    implementation("com.google.mlkit:text-recognition-chinese:16.0.0")
    implementation("com.google.mlkit:text-recognition-devanagari:16.0.0")
    implementation("com.google.mlkit:text-recognition-japanese:16.0.0")
    implementation("com.google.mlkit:text-recognition-korean:16.0.0")
}

flutter {
    source = "../.."
}
