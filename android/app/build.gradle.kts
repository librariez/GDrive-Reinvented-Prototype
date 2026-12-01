import java.security.KeyStore
import java.security.MessageDigest

plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

android {
    namespace = "com.example.gdrive_reinvent"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        // TODO: Specify your own unique Application ID (https://developer.android.com/studio/build/application-id.html).
        applicationId = "com.example.gdrive_reinvent"
        // You can update the following values to match your application needs.
        // For more information, see: https://flutter.dev/to/review-gradle-config.
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        // Uses the version code from pubspec.yaml. When using split APKs, 1000 * ABI_VERSION
        // is added automatically by Flutter. (https://developer.android.com/studio/build/configure-apk-splits#configure-APK-versions)
        // You can force using the value of versionCode by specifying the `-P force-version-code-ignoring-abi=true`
        // flag during build.
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    buildTypes {
        release {
            // TODO: Add your own signing config for the release build.
            // Signing with the debug keys for now, so `flutter run --release` works.
            signingConfig = signingConfigs.getByName("debug")
        }
    }
}

val generateDebugAssetLinks = tasks.register("generateDebugAssetLinks") {
    val outputFile = rootProject.file("../github-pages-root/.well-known/assetlinks.json")

    doLast {
        val debugSigning = android.signingConfigs.getByName("debug")
        val keystoreFile = debugSigning.storeFile
            ?: error("The Android debug signing keystore is not configured.")
        val keyAlias = debugSigning.keyAlias
            ?: error("The Android debug signing key alias is not configured.")
        val keystorePassword = debugSigning.storePassword?.toCharArray()
            ?: charArrayOf()
        val keystore = KeyStore.getInstance(KeyStore.getDefaultType())
        keystoreFile.inputStream().use { keystore.load(it, keystorePassword) }

        val certificate = keystore.getCertificate(keyAlias)
            ?: error("The Android debug signing certificate was not found.")
        val fingerprint = MessageDigest.getInstance("SHA-256")
            .digest(certificate.encoded)
            .joinToString(":") { byte -> "%02X".format(byte.toInt() and 0xFF) }
        val assetLinks = listOf(
            mapOf(
                "relation" to listOf("delegate_permission/common.handle_all_urls"),
                "target" to mapOf(
                    "namespace" to "android_app",
                    "package_name" to android.defaultConfig.applicationId,
                    "sha256_cert_fingerprints" to listOf(fingerprint),
                ),
            ),
        )

        outputFile.parentFile.mkdirs()
        outputFile.writeText(
            groovy.json.JsonOutput.prettyPrint(
                groovy.json.JsonOutput.toJson(assetLinks),
            ) + "\n",
        )
    }
}

tasks.matching { it.name == "assembleDebug" }.configureEach {
    finalizedBy(generateDebugAssetLinks)
}

kotlin {
    compilerOptions {
        jvmTarget = org.jetbrains.kotlin.gradle.dsl.JvmTarget.JVM_17
    }
}

flutter {
    source = "../.."
}
