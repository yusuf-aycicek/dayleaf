package com.yusufaycicek.wallpaper_bridge

import android.content.Context
import android.graphics.Bitmap
import android.graphics.BitmapFactory
import android.graphics.Matrix
import android.media.ExifInterface
import android.net.Uri
import java.io.File
import java.io.IOException
import kotlin.math.max

/**
 * The user's background photo: one small upright JPEG in a private folder
 * that Android's backup leaves out, so it stays on this phone.
 */
internal object PhotoStore {
    private const val MAX_SIDE = 1600

    private fun folder(context: Context) = File(context.noBackupFilesDir, "photo")

    private fun file(context: Context, id: String) = File(folder(context), File(id).name)

    fun read(context: Context, id: String): ByteArray? =
        file(context, id).takeIf { it.isFile }?.readBytes()

    fun clear(context: Context) {
        folder(context).deleteRecursively()
    }

    /** Copies [uri], made smaller and upright, and returns the new id. */
    fun save(context: Context, uri: Uri): String {
        fun open() = context.contentResolver.openInputStream(uri)
            ?: throw IOException("The photo could not be opened")

        val bounds = BitmapFactory.Options().apply { inJustDecodeBounds = true }
        open().use { BitmapFactory.decodeStream(it, null, bounds) }
        val longest = max(bounds.outWidth, bounds.outHeight)
        if (longest <= 0) throw IOException("Not a picture")
        var sample = 1
        while (longest / (sample * 2) >= MAX_SIDE) sample *= 2
        val options = BitmapFactory.Options().apply { inSampleSize = sample }
        val decoded = open().use { BitmapFactory.decodeStream(it, null, options) }
            ?: throw IOException("Not a picture")

        val matrix = orientation(open().use { ExifInterface(it).getAttributeInt(TAG, 1) })
        val scale = MAX_SIDE.toFloat() / max(decoded.width, decoded.height)
        if (scale < 1) matrix.postScale(scale, scale)
        val upright =
            Bitmap.createBitmap(decoded, 0, 0, decoded.width, decoded.height, matrix, true)

        val dir = folder(context)
        if (!dir.isDirectory && !dir.mkdirs()) throw IOException("No room for the photo")
        // A new name each time: the wallpaper is redrawn when the id changes.
        val target = File(dir, "${System.currentTimeMillis()}.jpg")
        target.outputStream().use { upright.compress(Bitmap.CompressFormat.JPEG, 88, it) }
        dir.listFiles()?.forEach { if (it != target) it.delete() }
        return target.name
    }

    private const val TAG = ExifInterface.TAG_ORIENTATION

    private fun orientation(value: Int) = Matrix().apply {
        when (value) {
            ExifInterface.ORIENTATION_FLIP_HORIZONTAL -> postScale(-1f, 1f)
            ExifInterface.ORIENTATION_ROTATE_180 -> postRotate(180f)
            ExifInterface.ORIENTATION_FLIP_VERTICAL -> postScale(1f, -1f)
            ExifInterface.ORIENTATION_TRANSPOSE -> {
                postRotate(90f)
                postScale(-1f, 1f)
            }
            ExifInterface.ORIENTATION_ROTATE_90 -> postRotate(90f)
            ExifInterface.ORIENTATION_TRANSVERSE -> {
                postRotate(-90f)
                postScale(-1f, 1f)
            }
            ExifInterface.ORIENTATION_ROTATE_270 -> postRotate(-90f)
        }
    }
}
