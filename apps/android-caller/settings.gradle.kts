pluginManagement {
  repositories {
    google()
    // Use Google's mirror of Maven Central before the public endpoint. This
    // avoids transient 429 throttling on GitHub-hosted Android build runners.
    maven { url = uri("https://maven-central.storage-download.googleapis.com/maven2/") }
    mavenCentral()
    gradlePluginPortal()
  }
}
dependencyResolutionManagement {
  repositoriesMode.set(RepositoriesMode.FAIL_ON_PROJECT_REPOS)
  repositories {
    google()
    // Keep dependency resolution resilient when repo.maven.apache.org is rate limited.
    maven { url = uri("https://maven-central.storage-download.googleapis.com/maven2/") }
    mavenCentral()
  }
}
rootProject.name = "ServerCaller"
include(":app")
