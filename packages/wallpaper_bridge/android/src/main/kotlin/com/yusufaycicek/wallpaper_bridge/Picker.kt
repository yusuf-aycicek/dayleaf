package com.yusufaycicek.wallpaper_bridge

import android.app.Activity
import android.content.ActivityNotFoundException
import android.content.Context
import android.content.Intent
import android.net.Uri
import android.os.Build
import android.os.Handler
import android.os.Looper
import android.provider.MediaStore
import io.flutter.embedding.engine.plugins.activity.ActivityPluginBinding
import io.flutter.plugin.common.MethodChannel
import io.flutter.plugin.common.PluginRegistry
import java.io.ByteArrayOutputStream
import java.io.IOException
import kotlin.concurrent.thread

/**
 * The system's own pickers. They hand over one file the user chose, so no
 * storage or media permission is needed.
 */
internal class Picker : PluginRegistry.ActivityResultListener {
    private var binding: ActivityPluginBinding? = null
    private var pending: MethodChannel.Result? = null
    private var read: ((Context, Uri) -> Any?)? = null
    private val mainHandler = Handler(Looper.getMainLooper())

    fun attach(b: ActivityPluginBinding) {
        binding = b
        b.addActivityResultListener(this)
    }

    fun detach() {
        binding?.removeActivityResultListener(this)
        binding = null
    }

    fun pickText(result: MethodChannel.Result) {
        val intent = Intent(Intent.ACTION_OPEN_DOCUMENT)
            .addCategory(Intent.CATEGORY_OPENABLE)
            .setType("*/*")
            // File managers disagree on the type of a .csv file.
            .putExtra(
                Intent.EXTRA_MIME_TYPES,
                arrayOf("text/*", "application/csv", "application/vnd.ms-excel"),
            )
        start(listOf(intent), result) { context, uri ->
            context.contentResolver.openInputStream(uri)?.use { input ->
                val out = ByteArrayOutputStream()
                val buffer = ByteArray(16 * 1024)
                while (true) {
                    val n = input.read(buffer)
                    if (n < 0) break
                    out.write(buffer, 0, n)
                    if (out.size() > MAX_TEXT) throw IOException("The file is too large")
                }
                out.toByteArray()
            } ?: throw IOException("The file could not be opened")
        }
    }

    /** Saves the chosen photo with [PhotoStore] and answers with its id. */
    fun pickPhoto(result: MethodChannel.Result) {
        val document = Intent(Intent.ACTION_OPEN_DOCUMENT)
            .addCategory(Intent.CATEGORY_OPENABLE)
            .setType("image/*")
        val intents = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
            listOf(Intent(MediaStore.ACTION_PICK_IMAGES).setType("image/*"), document)
        } else {
            listOf(document)
        }
        start(intents, result, PhotoStore::save)
    }

    /** Opens the first of [intents] that the phone has an app for. */
    private fun start(
        intents: List<Intent>,
        result: MethodChannel.Result,
        read: (Context, Uri) -> Any?,
    ) {
        val activity = binding?.activity
        if (activity == null) {
            result.error("NO_ACTIVITY", "The app is not in the foreground", null)
            return
        }
        // Only one picker at a time; an older call counts as cancelled.
        pending?.success(null)
        pending = result
        this.read = read
        for (intent in intents) {
            try {
                activity.startActivityForResult(intent, REQUEST)
                return
            } catch (_: ActivityNotFoundException) {
                // Try the next one.
            }
        }
        pending = null
        result.error("NO_PICKER", "No app can open files", null)
    }

    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?): Boolean {
        if (requestCode != REQUEST) return false
        val result = pending ?: return true
        val reader = read
        pending = null
        read = null
        val uri = data?.data
        val activity = binding?.activity
        if (resultCode != Activity.RESULT_OK || uri == null || activity == null || reader == null) {
            result.success(null)
            return true
        }
        // Reading a photo takes a moment: keep it off the main thread.
        thread {
            try {
                val value = reader(activity, uri)
                mainHandler.post { result.success(value) }
            } catch (e: Exception) {
                mainHandler.post { result.error("READ_FAILED", e.message, null) }
            }
        }
        return true
    }

    private companion object {
        const val REQUEST = 0xDA1
        const val MAX_TEXT = 1024 * 1024
    }
}
