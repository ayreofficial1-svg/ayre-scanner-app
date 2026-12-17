import java.util.Properties

plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
    // Both sign-in and push need Firebase. Validate the selected variant's
    // google-services.json before an unusable APK reaches a tester.
    id("com.google.gms.google-services")
}

// Local sideloads can still use the debug key. Production jobs should set
// ORG_GRADLE_PROJECT_requireReleaseSigning=true to forbid that fallback.
val requireReleaseSigning = providers.gradleProperty("requireReleaseSigning")
    .orElse("false").get().toBooleanStrictOrNull()
    ?: throw GradleException("requireReleaseSigning must be true or false.")
val keyPropertiesFile = rootProject.file("key.properties")
val hasReleaseSigning = keyPropertiesFile.exists()
val signingProperties = Properties()
if (hasReleaseSigning) {
    keyPropertiesFile.inputStream().use { signingProperties.load(it) }
} else if (requireReleaseSigning) {
    throw GradleException("Release signing requires android/key.properties.")
} else {
    logger.warn("No android/key.properties. Release builds use the DEBUG key for local testing only.")
}

fun signingValue(name: String): String = signingProperties.getProperty(name)
    ?.takeIf { it.isNotBlank() }
    ?: throw GradleException("Missing $name in android/key.properties.")

android {
    namespace = "com.example.ayre_scanner"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        // Provisional testing ID. Replace together with google-services.json.
        applicationId = "com.example.ayre_scanner"
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    signingConfigs {
        if (hasReleaseSigning) {
            create("release") {
                // Relative paths resolve from android/app, as in Flutter's template.
                val keystore = file(signingValue("storeFile"))
                if (!keystore.isFile || !keystore.canRead()) {
                    throw GradleException("Check storeFile in android/key.properties. Keystore is unreadable.")
                }
                val alias = signingValue("keyAlias")
                if (requireReleaseSigning && (keystore.name.equals("debug.keystore", true) ||
                        alias.equals("androiddebugkey", true))) {
                    throw GradleException("Production signing cannot use the Android debug key.")
                }
                storeFile = keystore
                storePassword = signingValue("storePassword")
                keyAlias = alias
                keyPassword = signingValue("keyPassword")
            }
        }
    }

    buildTypes {
        release {
            signingConfig = signingConfigs.getByName(
                if (hasReleaseSigning) "release" else "debug"
            )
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
