package com.carriez.flutter_hbb

import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.os.Build
import androidx.core.app.NotificationCompat
import androidx.core.app.NotificationManagerCompat
import androidx.core.app.Person
import androidx.core.app.RemoteInput

/**
 * Neo Desk: the technician's chat messages as a notification while Neo Desk is
 * minimized, with a reply field right in the notification.
 */
internal object NdChatNotify {
    private const val CHANNEL = "nd_chat"
    private const val ID_OFFSET = 7300
    private const val KEY_REPLY = "nd_reply"
    const val ACTION_REPLY = "com.carriez.flutter_hbb.ND_CHAT_REPLY"
    const val EXTRA_ID = "nd_conn"

    private data class Line(val text: String, val mine: Boolean, val time: Long)
    private data class Thread(val name: String, val lines: MutableList<Line> = mutableListOf())

    private val threads = mutableMapOf<Int, Thread>()
    private var meLabel = "Me"
    private var replyLabel = "Reply"
    private var channelName = "Chat"

    fun labels(me: String, reply: String, channel: String) {
        meLabel = me
        replyLabel = reply
        channelName = channel
    }

    fun show(ctx: Context, id: Int, name: String, text: String) {
        val t = threads.getOrPut(id) { Thread(name) }
        t.lines.add(Line(text, false, System.currentTimeMillis()))
        while (t.lines.size > 10) t.lines.removeAt(0)
        post(ctx, id, alert = true)
    }

    fun mine(ctx: Context, id: Int, text: String) {
        val t = threads[id] ?: return
        t.lines.add(Line(text, true, System.currentTimeMillis()))
        while (t.lines.size > 10) t.lines.removeAt(0)
        post(ctx, id, alert = false)
    }

    fun clear(ctx: Context) {
        val nm = NotificationManagerCompat.from(ctx)
        for (id in threads.keys) nm.cancel(ID_OFFSET + id)
        threads.clear()
    }

    private fun channel(ctx: Context) {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.O) return
        val nm = ctx.getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
        if (nm.getNotificationChannel(CHANNEL) != null) return
        nm.createNotificationChannel(
            NotificationChannel(CHANNEL, channelName, NotificationManager.IMPORTANCE_HIGH)
        )
    }

    private fun post(ctx: Context, id: Int, alert: Boolean) {
        val t = threads[id] ?: return
        channel(ctx)
        val me = Person.Builder().setName(meLabel).build()
        val them = Person.Builder().setName(t.name).build()
        val style = NotificationCompat.MessagingStyle(me)
        for (l in t.lines) style.addMessage(l.text, l.time, if (l.mine) null else them)

        val mutable = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) PendingIntent.FLAG_MUTABLE else 0
        val replyIntent = Intent(ctx, NdChatReplyReceiver::class.java).apply {
            action = ACTION_REPLY
            putExtra(EXTRA_ID, id)
        }
        val replyPending = PendingIntent.getBroadcast(
            ctx, ID_OFFSET + id, replyIntent, PendingIntent.FLAG_UPDATE_CURRENT or mutable
        )
        val input = RemoteInput.Builder(KEY_REPLY).setLabel(replyLabel).build()
        val action = NotificationCompat.Action.Builder(R.mipmap.ic_stat_logo, replyLabel, replyPending)
            .addRemoteInput(input)
            .setAllowGeneratedReplies(true)
            .setSemanticAction(NotificationCompat.Action.SEMANTIC_ACTION_REPLY)
            .build()

        val immutable = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) PendingIntent.FLAG_IMMUTABLE else 0
        val open = ctx.packageManager.getLaunchIntentForPackage(ctx.packageName)?.apply {
            addFlags(Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_REORDER_TO_FRONT)
        }
        val openPending = open?.let {
            PendingIntent.getActivity(ctx, ID_OFFSET + id, it, PendingIntent.FLAG_UPDATE_CURRENT or immutable)
        }

        val n = NotificationCompat.Builder(ctx, CHANNEL)
            .setSmallIcon(R.mipmap.ic_stat_logo)
            .setStyle(style)
            .setCategory(NotificationCompat.CATEGORY_MESSAGE)
            .setPriority(NotificationCompat.PRIORITY_HIGH)
            .setOnlyAlertOnce(!alert)
            .setAutoCancel(true)
            .setContentIntent(openPending)
            .addAction(action)
            .build()
        try {
            NotificationManagerCompat.from(ctx).notify(ID_OFFSET + id, n)
        } catch (_: SecurityException) {
            // No notification permission: nothing to show.
        }
    }

    fun replyText(intent: Intent): String? =
        RemoteInput.getResultsFromIntent(intent)?.getCharSequence(KEY_REPLY)?.toString()
}

/** Takes a reply typed in the chat notification to Flutter, which sends it. */
class NdChatReplyReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        if (intent.action != NdChatNotify.ACTION_REPLY) return
        val id = intent.getIntExtra(NdChatNotify.EXTRA_ID, -1)
        val text = NdChatNotify.replyText(intent)?.trim()
        if (id < 0 || text.isNullOrEmpty()) return
        MainActivity.flutterMethodChannel?.invokeMethod(
            "nd_chat_reply", mapOf("id" to id, "text" to text)
        )
        NdChatNotify.mine(context, id, text)
    }
}
