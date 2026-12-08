// Top-level build file untuk proyek Flutter (template bawaan Flutter).
// Versi plugin Android dan Kotlin dideklarasikan di settings.gradle.kts;
// plugin Gradle Flutter sudah ada di classpath lewat includeBuild di
// settings, jadi TIDAK dideklarasikan lagi di sini.
allprojects {
    repositories {
        google()
        mavenCentral()
    }
}

val newBuildDir: Directory = rootProject.layout.buildDirectory.dir("../../build").get()
rootProject.layout.buildDirectory.value(newBuildDir)

subprojects {
    val newSubprojectBuildDir: Directory = newBuildDir.dir(project.name)
    project.layout.buildDirectory.value(newSubprojectBuildDir)
}
subprojects {
    project.evaluationDependsOn(":app")
}

tasks.register<Delete>("clean") {
    delete(rootProject.layout.buildDirectory)
}
