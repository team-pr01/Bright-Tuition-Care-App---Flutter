import java.io.FileInputStream
import java.util.Properties

plugins {
    id("com.android.application")
    id("kotlin-android")
    // ✅ Firebase plugin
    id("com.google.gms.google-services")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

val keystoreProperties = Properties()
val keystorePropertiesFile = rootProject.file("key.properties")

require(keystorePropertiesFile.exists()) {
    "Missing android/key.properties. Configure your upload keystore first."
}

keystoreProperties.load(FileInputStream(keystorePropertiesFile))

android {
    namespace = "com.btc.btcclient"
    compileSdk = 37
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
        isCoreLibraryDesugaringEnabled = true
    }

    kotlinOptions {
        jvmTarget = JavaVersion.VERSION_17.toString()
    }

    defaultConfig {
        applicationId = "com.btc.btcclient"
        minSdk = flutter.minSdkVersion
        targetSdk = 36
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    signingConfigs {
        create("release") {
            keyAlias = keystoreProperties.getProperty("keyAlias")
            keyPassword = keystoreProperties.getProperty("keyPassword")
            storeFile = file(
                keystoreProperties.getProperty("storeFile")
            )
            storePassword = keystoreProperties.getProperty("storePassword")
        }
    }

    buildTypes {
        release {
            signingConfig = signingConfigs.getByName("release")
            
        }
    }
}

flutter {
    source = "../.."
}

// ✅ Firebase dependencies
dependencies {
    // ✅ Core library desugaring (for Java 8+ features)
    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.0.3")
    
    // ✅ Google Play Services base
    implementation("com.google.android.gms:play-services-base:18.2.0")
    
    // ✅ Firebase BoM (Bill of Materials) - Manages Firebase versions
    implementation(platform("com.google.firebase:firebase-bom:33.7.0"))
    
    // ✅ Firebase Cloud Messaging
    implementation("com.google.firebase:firebase-messaging")
}