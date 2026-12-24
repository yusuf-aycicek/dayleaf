package com.yusufaycicek.wallpaper_bridge

import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.content.SharedPreferences
import android.view.View
import android.widget.RemoteViews

/**
 * The day's content as a home screen card.
 *
 * Dart decides what the day shows and pushes a snapshot ([save]); the widget
 * only draws it, so it can never disagree with the app. "I know this" is
 * stored as a pending mark that Dart moves into the progress the next time
 * it runs ([pendingKnown], [clearKnown]).
 */
class DayleafWidget : AppWidgetProvider() {
    override fun onUpdate(context: Context, manager: AppWidgetManager, ids: IntArray) {
        ids.forEach { manager.updateAppWidget(it, views(context)) }
    }

    override fun onReceive(context: Context, intent: Intent) {
        super.onReceive(context, intent)
        if (intent.action != ACTION_KNOW) return
        val p = prefs(context)
        val id = p.getString(ITEM_ID, null)
        // A tap on an old card (the day changed meanwhile) marks nothing.
        if (id == null || id != intent.getStringExtra(ITEM_ID) || !p.getBoolean(CAN_MARK, false)) return
        val pending = p.getStringSet(PENDING, emptySet()).orEmpty() + id
        p.edit().putStringSet(PENDING, pending).putBoolean(KNOWN, true).apply()
        refresh(context)
    }

    companion object {
        private const val ACTION_KNOW = "com.yusufaycicek.dayleaf.WIDGET_KNOW"
        private const val PREFS = "dayleaf_widget"
        private const val PENDING = "pendingKnown"
        private const val ITEM_ID = "itemId"
        private const val CAN_MARK = "canMark"
        private const val KNOWN = "known"
        private val TEXTS = listOf(ITEM_ID, "badge", "title", "subtitle", "knowLabel")

        private fun prefs(context: Context): SharedPreferences =
            context.getSharedPreferences(PREFS, Context.MODE_PRIVATE)

        fun save(context: Context, snapshot: Map<String, Any?>) {
            val edit = prefs(context).edit()
            TEXTS.forEach { edit.putString(it, snapshot[it] as? String) }
            edit.putBoolean(CAN_MARK, snapshot[CAN_MARK] == true)
            edit.putBoolean(KNOWN, snapshot[KNOWN] == true)
            edit.apply()
            refresh(context)
        }

        /** Whether the app has been set up and chose a leaf. */
        fun hasLeaf(context: Context): Boolean = prefs(context).contains(ITEM_ID)

        fun pendingKnown(context: Context): List<String> =
            prefs(context).getStringSet(PENDING, emptySet()).orEmpty().toList()

        /** Removes only [ids]: a tap made meanwhile stays pending. */
        fun clearKnown(context: Context, ids: List<String>) {
            val left = prefs(context).getStringSet(PENDING, emptySet()).orEmpty() - ids.toSet()
            prefs(context).edit().putStringSet(PENDING, left).apply()
        }

        private fun refresh(context: Context) {
            val manager = AppWidgetManager.getInstance(context) ?: return
            val ids = manager.getAppWidgetIds(ComponentName(context, DayleafWidget::class.java))
            if (ids.isNotEmpty()) manager.updateAppWidget(ids, views(context))
        }

        private fun views(context: Context): RemoteViews {
            val p = prefs(context)
            val v = RemoteViews(context.packageName, R.layout.dl_widget)
            val flags = PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
            context.packageManager.getLaunchIntentForPackage(context.packageName)?.let {
                v.setOnClickPendingIntent(
                    R.id.dl_widget_root,
                    PendingIntent.getActivity(context, 0, it, flags),
                )
            }
            val title = p.getString("title", null)
            val subtitle = p.getString("subtitle", null)
            v.setTextViewText(R.id.dl_widget_badge, p.getString("badge", null) ?: "DAYLEAF")
            v.setTextViewText(
                R.id.dl_widget_title,
                title ?: context.getString(R.string.dl_widget_empty),
            )
            v.setTextViewText(R.id.dl_widget_subtitle, subtitle.orEmpty())
            val canMark = title != null && p.getBoolean(CAN_MARK, false)
            // Two buttons rather than one recoloured: the launcher resolves the
            // layout's colours, so they follow a light/dark switch.
            val known = p.getBoolean(KNOWN, false)
            v.setViewVisibility(R.id.dl_widget_know, visible(canMark && !known))
            v.setViewVisibility(R.id.dl_widget_known, visible(canMark && known))
            if (canMark) {
                val label = p.getString("knowLabel", null).orEmpty()
                v.setTextViewText(R.id.dl_widget_know, label)
                v.setTextViewText(R.id.dl_widget_known, "✓ $label")
                val tap = Intent(context, DayleafWidget::class.java)
                    .setAction(ACTION_KNOW)
                    .putExtra(ITEM_ID, p.getString(ITEM_ID, null))
                v.setOnClickPendingIntent(
                    R.id.dl_widget_know,
                    PendingIntent.getBroadcast(context, 1, tap, flags),
                )
            }
            return v
        }

        private fun visible(on: Boolean) = if (on) View.VISIBLE else View.GONE
    }
}
