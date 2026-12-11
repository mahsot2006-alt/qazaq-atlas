allprojects {
    repositories {
        google()
        mavenCentral()
    }
}

val localProperties = java.util.Properties().apply {
    val propertiesFile = rootProject.file("local.properties")
    if (propertiesFile.exists()) propertiesFile.inputStream().use { load(it) }
}
// gen_snapshot on Windows needs ASCII paths for both its input and output.
// An optional local alias points to the same project; other machines keep the default.
val asciiProjectRoot = localProperties.getProperty("atlas.asciiProjectRoot")
if (asciiProjectRoot != null) {
    require(asciiProjectRoot.all { it.code < 128 }) { "atlas.asciiProjectRoot must use ASCII characters" }
    require(file(asciiProjectRoot).canonicalFile == rootDir.parentFile.canonicalFile) {
        "atlas.asciiProjectRoot must point to this Flutter project"
    }
    extra["atlasAsciiProjectRoot"] = asciiProjectRoot
}

val newBuildDir: Directory = if (asciiProjectRoot != null) {
    rootProject.layout.projectDirectory.dir("$asciiProjectRoot/build")
} else {
    rootProject.layout.buildDirectory
        .dir("../../build")
        .get()
}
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
