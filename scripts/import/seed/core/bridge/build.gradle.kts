import com.gradleup.tapmoc.configureJavaCompatibility
import mihon.gradle.extensions.mihonx

plugins {
    kotlin("jvm")
    alias(libs.plugins.kotlin.serialization)
    alias(mihonx.plugins.spotless)
}

configureJavaCompatibility(mihonx.versions.java.get().toInt())

dependencies {
    api(libs.kotlinx.serialization.json)

    testImplementation(libs.junit.jupiter)
    testImplementation(libs.kotest.assertions)
    testRuntimeOnly(libs.junit.platform.launcher)
}

tasks.withType<Test>().configureEach {
    useJUnitPlatform()
    testLogging {
        events("passed", "skipped", "failed")
    }
}
