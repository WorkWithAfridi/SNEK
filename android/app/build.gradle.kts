import java.util.Properties

plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

// Signing material lives outside the repository. Override for CI/other machines.
val releaseSigningPropertiesFile = System.getenv("SNEK_SIGNING_PROPERTIES")
    ?.let { file(it) }
    ?: rootProject.file("../../signingbackup/SNEK/key.properties")
val releaseSigningProperties = Properties().apply {
    if (releaseSigningPropertiesFile.isFile) {
        releaseSigningPropertiesFile.inputStream().use(::load)
    }
}
val releaseStorePath = releaseSigningProperties.getProperty("storeFile")
val releaseSigningReady = listOf(
    releaseStorePath,
    releaseSigningProperties.getProperty("storePassword"),
    releaseSigningProperties.getProperty("keyAlias"),
    releaseSigningProperties.getProperty("keyPassword"),
).all { !it.isNullOrBlank() } &&
    releaseStorePath?.let { releaseSigningPropertiesFile.parentFile.resolve(it).isFile } == true

if (!releaseSigningReady && gradle.startParameter.taskNames.any { "release" in it.lowercase() }) {
    error("Release signing is not configured. Configure ../../signingbackup/SNEK/key.properties or set SNEK_SIGNING_PROPERTIES to the signing properties file.")
}

android {
    namespace = "game.workwithafridi.snek"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        // TODO: Specify your own unique Application ID (https://developer.android.com/studio/build/application-id.html).
        applicationId = "game.workwithafridi.snek"
        // You can update the following values to match your application needs.
        // For more information, see: https://flutter.dev/to/review-gradle-config.
        minSdk = flutter.minSdkVersion
        targetSdk = 36
        // Uses the version code from pubspec.yaml. When using split APKs, 1000 * ABI_VERSION
        // is added automatically by Flutter. (https://developer.android.com/studio/build/configure-apk-splits#configure-APK-versions)
        // You can force using the value of versionCode by specifying the `-P force-version-code-ignoring-abi=true`
        // flag during build.
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    signingConfigs {
        create("release") {
            storeFile = releaseStorePath?.let { releaseSigningPropertiesFile.parentFile.resolve(it) }
            storePassword = releaseSigningProperties.getProperty("storePassword")
            keyAlias = releaseSigningProperties.getProperty("keyAlias")
            keyPassword = releaseSigningProperties.getProperty("keyPassword")
        }
    }

    buildTypes {
        release {
            signingConfig = signingConfigs.getByName("release")
        }
    }
}

kotlin {
    compilerOptions {
        jvmTarget = org.jetbrains.kotlin.gradle.dsl.JvmTarget.JVM_17
    }
}

flutter {
    source = "../.."
}
