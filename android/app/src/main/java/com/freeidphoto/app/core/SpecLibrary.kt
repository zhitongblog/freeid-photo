package com.freeidphoto.app.core

import kotlinx.serialization.json.Json

class SpecLibrary(val specs: List<PhotoSpec>) {
    val countries: List<String> = specs.map { it.country }.distinct().sorted()

    fun spec(id: String): PhotoSpec? = specs.firstOrNull { it.id == id }

    fun specsForCountry(country: String): List<PhotoSpec> =
        specs.filter { it.country.equals(country, ignoreCase = true) }

    companion object {
        private val json = Json { ignoreUnknownKeys = true }

        fun fromJsonStrings(payloads: List<String>): SpecLibrary {
            val loaded = payloads.map { json.decodeFromString<PhotoSpec>(it) }
                .sortedWith(compareBy({ it.country }, { it.id }))
            return SpecLibrary(loaded)
        }

        fun loadFromClassLoader(classLoader: ClassLoader = SpecLibrary::class.java.classLoader!!): SpecLibrary {
            val specsDir = classLoader.getResource("Specs")
                ?: error("Could not locate Specs resource directory")
            val dir = java.io.File(specsDir.toURI())
            val jsonFiles = dir.listFiles { f -> f.isFile && f.extension == "json" }
                ?.sortedBy { it.name }
                ?: emptyList()
            return fromJsonStrings(jsonFiles.map { it.readText(Charsets.UTF_8) })
        }
    }
}
