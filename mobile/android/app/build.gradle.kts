import java.util.Properties

plugins {
    id("com.android.application")
    id("kotlin-android")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

val signingFile = rootProject.file("key.properties")
val ciStore = System.getenv("V2_KEYSTORE_FILE")
val canSign = ciStore != null || signingFile.isFile
if (gradle.startParameter.taskNames.any { it.contains("release", ignoreCase = true) }) {
    check(canSign) { "Configure a private V2 upload key before a release build." }
}
val uploadKey = Properties().apply {
    if (ciStore != null) {
        setProperty("storeFile", ciStore)
        setProperty("storePassword", requireNotNull(System.getenv("V2_STORE_PASSWORD")))
        setProperty("keyAlias", requireNotNull(System.getenv("V2_KEY_ALIAS")))
        setProperty("keyPassword", requireNotNull(System.getenv("V2_KEY_PASSWORD")))
    } else if (signingFile.isFile) {
        signingFile.inputStream().use { load(it) }
    }
}

android {
    namespace = "vn.firstaid.community.v2"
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
        applicationId = "vn.firstaid.community.v2"
        // You can update the following values to match your application needs.
        // For more information, see: https://flutter.dev/to/review-gradle-config.
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    signingConfigs {
        if (canSign) {
            create("upload") {
                storeFile = rootProject.file(uploadKey.getProperty("storeFile"))
                storePassword = uploadKey.getProperty("storePassword")
                keyAlias = uploadKey.getProperty("keyAlias")
                keyPassword = uploadKey.getProperty("keyPassword")
            }
        }
    }

    buildTypes {
        release {
            signingConfig = signingConfigs.findByName("upload")
        }
    }
}

flutter {
    source = "../.."
}

dependencies {
    // Bundle the Latin OCR model so the first scan works without a network.
    implementation("com.google.mlkit:text-recognition:16.0.1")
}
