allprojects {
    repositories {
        google()
        mavenCentral()
    }
}

val osName = System.getProperty("os.name")?.lowercase().orEmpty()
val buildDirFromEnv = System.getenv("VARANIBEN_BUILD_DIR")?.takeIf { it.isNotBlank() }
val resolvedBuildDirPath =
    buildDirFromEnv
        ?: if (osName.contains("windows")) {
            val systemDrive = System.getenv("SystemDrive")?.takeIf { it.isNotBlank() } ?: "C:"
            "$systemDrive/gradle-build/varaniben"
        } else {
            val tmpDir = System.getProperty("java.io.tmpdir") ?: "/tmp"
            "$tmpDir/varaniben-gradle-build"
        }

val newBuildDir = file(resolvedBuildDirPath)
rootProject.layout.buildDirectory.set(newBuildDir)

subprojects {
    project.layout.buildDirectory.set(newBuildDir.resolve(project.name))
}
subprojects {
    project.evaluationDependsOn(":app")
}

tasks.register<Delete>("clean") {
    delete(newBuildDir)
}
