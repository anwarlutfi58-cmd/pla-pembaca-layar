plugins {
    id("com.android.application")
    id("kotlin-android")
    id("dev.flutter.flutter-gradle-plugin")
}

dependencies {
    // Terjemahan lokal di perangkat (ML Kit Translate, on-device):
    // model bahasa diunduh per bahasa saat pengguna memilihnya, lalu
    // terjemahan jalan offline tanpa internet dan tanpa server cloud.
    implementation("com.google.mlkit:translate:17.0.3")
    implementation("com.google.mlkit:text-recognition:16.0.0")
    testImplementation("junit:junit:4.13.2")
}

android {
    namespace = "id.pla.pembacalayar"
    compileSdk = flutter.compileSdkVersion
    // Plugin shared_preferences_android butuh NDK 26.1.10909125.
    ndkVersion = "26.1.10909125"

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    kotlinOptions {
        jvmTarget = JavaVersion.VERSION_17.toString()
    }

    defaultConfig {
        applicationId = "id.pla.pembacalayar"
        // Paling rendah Android 8 (API 26) supaya ikon adaptif dan
        // layanan latar depan bekerja dengan baik.
        minSdk = 26
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    // Kunci rilis TETAP yang sama dengan PLA Game / PLA Manager:
    // dibaca dari environment yang diisi workflow dari secret repo
    // (PLA_KEYSTORE_BASE64 didekode menjadi PLA_KEYSTORE_FILE di CI).
    // Bila env tidak ada (misalnya secret belum dipasang di repo ini),
    // rilis jatuh ke kunci debug seperti dulu — jangan klaim tanda
    // tangannya sama bila secret belum ada.
    signingConfigs {
        create("plaRelease") {
            val keystorePath = System.getenv("PLA_KEYSTORE_FILE")
            if (!keystorePath.isNullOrBlank()) {
                storeFile = file(keystorePath)
                storePassword = System.getenv("PLA_KEYSTORE_PASSWORD")
                keyAlias = System.getenv("PLA_KEY_ALIAS")
                keyPassword = System.getenv("PLA_KEY_PASSWORD")
                    ?: System.getenv("PLA_KEYSTORE_PASSWORD")
            }
        }
    }

    buildTypes {
        release {
            // Gagal keras bila kunci PLA tidak ada: workflow
            // berhenti sebelum build bila secret kosong, dan di
            // sini rilis TIDAK pernah jatuh ke kunci debug.
            signingConfig = signingConfigs.getByName("plaRelease")
            // Rilis compact: buang kode dan resource yang tidak terpakai
            // (R8 + shrinkResources). Tidak ada fitur yang dikorbankan:
            // proguard-rules.pro menjaga semua kelas Flutter, plugin,
            // dan layanan native aplikasi ini.
            isMinifyEnabled = true
            isShrinkResources = true
            proguardFiles(
                getDefaultProguardFile("proguard-android-optimize.txt"),
                "proguard-rules.pro",
            )
        }
    }
}

flutter {
    source = "../.."
}
