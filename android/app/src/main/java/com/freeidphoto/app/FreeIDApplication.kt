package com.freeidphoto.app

import android.app.Application
import com.freeidphoto.app.core.PhotoSpec
import com.freeidphoto.app.core.SpecLibrary
import kotlinx.serialization.json.Json

class FreeIDApplication : Application() {
    lateinit var specLibrary: SpecLibrary
        private set

    override fun onCreate() {
        super.onCreate()
        specLibrary = loadSpecsFromAssets()
    }

    private fun loadSpecsFromAssets(): SpecLibrary {
        val json = Json { ignoreUnknownKeys = true }
        val names = assets.list("specs")?.filter { it.endsWith(".json") }?.sorted() ?: emptyList()
        val specs = names.map { name ->
            assets.open("specs/$name").bufferedReader(Charsets.UTF_8).use { reader ->
                json.decodeFromString<PhotoSpec>(reader.readText())
            }
        }
        return SpecLibrary(specs)
    }
}
