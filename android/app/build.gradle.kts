plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

// İmza: GitHub Actions, IMZA_PAROLASI'ndan anahtarı üretip bu ortam
// değişkenleriyle verir. Anahtar depoda tutulmaz.
val imzaDeposu: String? = System.getenv("KIZILELMA_KEYSTORE")
val imzaParolasi: String? = System.getenv("KIZILELMA_DEPO_PAROLASI")

android {
    namespace = "com.kizilelma.kizilelma"
    // flutter_local_notifications ve androidx.core 1.19 en az API 37 ile derlenmeyi istiyor.
    compileSdk = 37
    ndkVersion = flutter.ndkVersion

    compileOptions {
        isCoreLibraryDesugaringEnabled = true
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        applicationId = "com.kizilelma.kizilelma"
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

    signingConfigs {
        if (imzaDeposu != null && imzaParolasi != null) {
            create("kalici") {
                storeFile = file(imzaDeposu)
                storeType = "pkcs12"
                storePassword = imzaParolasi
                keyAlias = "kizilelma"
                keyPassword = imzaParolasi
            }
        }
    }

    buildTypes {
        release {
            // Kalıcı anahtar yoksa (bulut bilgisayarında deneme) debug anahtarı.
            signingConfig = if (imzaDeposu != null && imzaParolasi != null) {
                signingConfigs.getByName("kalici")
            } else {
                signingConfigs.getByName("debug")
            }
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

dependencies {
    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.4")
}
