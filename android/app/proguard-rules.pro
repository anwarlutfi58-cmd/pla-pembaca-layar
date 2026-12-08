# Aturan ProGuard / R8 untuk build rilis PLA Pembaca Layar.
# Rilis memakai isMinifyEnabled + isShrinkResources supaya APK compact.
# Aturan di bawah menjaga semua yang dipakai aplikasi ini supaya tidak
# ada fitur yang hilang saat kode yang tidak terpakai dibuang.

# Flutter dan plugin-pluginnya.
-keep class io.flutter.app.** { *; }
-keep class io.flutter.plugin.** { *; }
-keep class io.flutter.util.** { *; }
-keep class io.flutter.view.** { *; }
-keep class io.flutter.embedding.** { *; }
-keep class io.flutter.plugins.** { *; }
-keep class io.flutter.embedding.engine.** { *; }

# Layanan native aplikasi ini (AccessibilityService, receiver, activity).
-keep class id.pla.pembacalayar.** { *; }

# Text-to-Speech dan kelas Android yang dipakai lewat refleksi.
-keepattributes *Annotation*
-keepattributes Signature
-keepattributes Exceptions

# Jangan beri peringatan untuk pustaka yang tidak dipakai langsung.
-dontwarn android.**
-dontwarn io.flutter.**
-dontwarn com.google.**
