package com.yusufaycicek.wallpaper_bridge

import android.annotation.SuppressLint
import android.app.PendingIntent
import android.app.job.JobInfo
import android.app.job.JobParameters
import android.app.job.JobScheduler
import android.app.job.JobService
import android.content.ComponentName
import android.content.Context
import android.os.Build
import android.os.Handler
import android.os.Looper
import android.service.quicksettings.Tile
import android.service.quicksettings.TileService
import android.util.Log
import io.flutter.FlutterInjector
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.embedding.engine.dart.DartExecutor

/**
 * The "New leaf" Quick Settings tile. A tap starts [NewLeafJob]; before the
 * app has been set up there is nothing to draw, so the tap opens the app.
 */
class NewLeafTile : TileService() {
    override fun onStartListening() {
        listening = this
        show()
    }

    override fun onStopListening() {
        listening = null
    }

    override fun onClick() {
        if (DayleafWidget.hasLeaf(this)) {
            NewLeafJob.start(this)
            show()
        } else {
            openApp()
        }
    }

    private fun show() {
        val tile = qsTile ?: return
        tile.state = if (NewLeafJob.busy) Tile.STATE_ACTIVE else Tile.STATE_INACTIVE
        tile.label = getString(R.string.dl_tile_label)
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
            tile.subtitle = if (NewLeafJob.busy) getString(R.string.dl_tile_busy) else "Dayleaf"
        }
        tile.updateTile()
    }

    @SuppressLint("StartActivityAndCollapseDeprecated")
    private fun openApp() {
        val intent = packageManager.getLaunchIntentForPackage(packageName) ?: return
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.UPSIDE_DOWN_CAKE) {
            startActivityAndCollapse(
                PendingIntent.getActivity(this, 0, intent, PendingIntent.FLAG_IMMUTABLE),
            )
        } else {
            @Suppress("DEPRECATION")
            startActivityAndCollapse(intent)
        }
    }

    companion object {
        // Only between onStartListening and onStopListening.
        @SuppressLint("StaticFieldLeak")
        private var listening: NewLeafTile? = null

        fun refresh() {
            listening?.show()
        }
    }
}

/**
 * Runs the Dart entry point `newLeafMain` in a headless engine: it draws and
 * sets the wallpaper, then reports back with [finished].
 */
class NewLeafJob : JobService() {
    private var engine: FlutterEngine? = null
    private var params: JobParameters? = null

    override fun onStartJob(params: JobParameters): Boolean {
        this.params = params
        running = this
        NewLeafTile.refresh()
        val loader = FlutterInjector.instance().flutterLoader()
        if (!loader.initialized()) loader.startInitialization(applicationContext)
        loader.ensureInitializationCompleteAsync(
            applicationContext,
            null,
            Handler(Looper.getMainLooper()),
        ) {
            // Stopped by the system while the loader was starting.
            if (running !== this) return@ensureInitializationCompleteAsync
            engine = FlutterEngine(applicationContext).also {
                it.dartExecutor.executeDartEntrypoint(
                    DartExecutor.DartEntrypoint(
                        loader.findAppBundlePath(),
                        "package:dayleaf/platform/background_tasks.dart",
                        "newLeafMain",
                    ),
                )
            }
        }
        return true
    }

    /** Out of time: the next tap tries again. */
    override fun onStopJob(params: JobParameters): Boolean {
        close()
        return false
    }

    private fun close() {
        engine?.destroy()
        engine = null
        if (running === this) running = null
        busy = false
        NewLeafTile.refresh()
    }

    companion object {
        private const val JOB_ID = 0xDA1

        @SuppressLint("StaticFieldLeak")
        private var running: NewLeafJob? = null

        /** From the tap until the wallpaper is set. */
        var busy = false
            private set

        fun start(context: Context) {
            if (busy) return
            val job = JobInfo.Builder(JOB_ID, ComponentName(context, NewLeafJob::class.java))
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
                job.setExpedited(true)
            } else {
                job.setOverrideDeadline(0)
            }
            val scheduler = context.getSystemService(JobScheduler::class.java)
            busy = scheduler.schedule(job.build()) == JobScheduler.RESULT_SUCCESS
        }

        /** Called on the main thread through the plugin of the job's engine. */
        fun finished(ok: Boolean) {
            val job = running ?: return
            if (!ok) Log.w("dayleaf", "The tile could not set the wallpaper")
            // Not inside the engine's own call: it is destroyed here.
            Handler(Looper.getMainLooper()).post {
                val params = job.params
                job.close()
                if (params != null) job.jobFinished(params, false)
            }
        }
    }
}
