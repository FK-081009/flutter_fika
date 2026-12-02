allprojects {
    repositories {
        google()
        mavenCentral()
    }
}

val newBuildDir: Directory =
    rootProject.layout.buildDirectory
        .dir("../../build")
        .get()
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

// PAKSA SEMUA PLUGIN / LIBRARY (TERMASUK GEOCODING) PAKAI COMPILE SDK 36
subprojects {
    project.configurations.configureEach {
        resolutionStrategy.eachDependency {
            if (requested.group == "androidx.core" && requested.name == "core-ktx") {
                useVersion("1.12.0")
            }
        }
    }
    plugins.whenPluginAdded {
        if (this is com.android.build.gradle.AppPlugin) {
            project.extensions.getByType(com.android.build.gradle.AppExtension::class.java).apply {
                compileSdkVersion(36)
            }
        }
        if (this is com.android.build.gradle.LibraryPlugin) {
            project.extensions.getByType(com.android.build.gradle.LibraryExtension::class.java).apply {
                compileSdkVersion(36)
            }
        }
    }
}