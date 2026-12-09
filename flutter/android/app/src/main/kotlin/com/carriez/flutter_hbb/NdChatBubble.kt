package com.carriez.flutter_hbb

import android.content.Context
import android.content.Intent
import android.content.res.Configuration
import android.graphics.PixelFormat
import android.graphics.Typeface
import android.graphics.drawable.GradientDrawable
import android.os.Build
import android.os.Handler
import android.os.Looper
import android.provider.Settings
import android.text.TextUtils
import android.util.TypedValue
import android.view.Gravity
import android.view.View
import android.view.WindowManager
import android.widget.LinearLayout
import android.widget.TextView

/**
 * Neo Desk: the technician's chat messages in a small window over any app
 * while they control the phone. Tapping it opens Neo Desk; it hides by itself.
 */
internal class NdChatBubble(context: Context) {
    private val ctx = context.applicationContext
    private val wm = ctx.getSystemService(Context.WINDOW_SERVICE) as WindowManager
    private val handler = Handler(Looper.getMainLooper())
    private val hide = Runnable { remove() }
    private var view: LinearLayout? = null
    private var nameView: TextView? = null
    private var textView: TextView? = null

    fun show(name: String, text: String) {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M && !Settings.canDrawOverlays(ctx)) return
        if (view == null && !add()) return
        nameView?.text = name
        textView?.text = text
        handler.removeCallbacks(hide)
        handler.postDelayed(hide, SHOW_MS)
    }

    fun remove() {
        handler.removeCallbacks(hide)
        val v = view ?: return
        view = null
        try {
            wm.removeView(v)
        } catch (_: Exception) {
        }
    }

    private fun dp(v: Int) = TypedValue.applyDimension(
        TypedValue.COMPLEX_UNIT_DIP, v.toFloat(), ctx.resources.displayMetrics
    ).toInt()

    private fun add(): Boolean {
        val dark = (ctx.resources.configuration.uiMode and Configuration.UI_MODE_NIGHT_MASK) ==
            Configuration.UI_MODE_NIGHT_YES
        val surface = if (dark) 0xFF1B2130.toInt() else 0xFFFFFFFF.toInt()
        val line = if (dark) 0xFF2C3444.toInt() else 0xFFE2E6EE.toInt()
        val ink = if (dark) 0xFFF1F4F9.toInt() else 0xFF141A24.toInt()
        val brand = if (dark) 0xFF7FB8A3.toInt() else 0xFF1E5945.toInt()

        val card = LinearLayout(ctx).apply {
            orientation = LinearLayout.VERTICAL
            setPadding(dp(16), dp(12), dp(16), dp(12))
            background = GradientDrawable().apply {
                setColor(surface)
                cornerRadius = dp(16).toFloat()
                setStroke(dp(1), line)
            }
            elevation = dp(8).toFloat()
            setOnClickListener { open() }
        }
        val name = TextView(ctx).apply {
            setTextColor(brand)
            setTextSize(TypedValue.COMPLEX_UNIT_SP, 13f)
            typeface = Typeface.DEFAULT_BOLD
            maxLines = 1
            ellipsize = TextUtils.TruncateAt.END
        }
        val text = TextView(ctx).apply {
            setTextColor(ink)
            setTextSize(TypedValue.COMPLEX_UNIT_SP, 15f)
            setPadding(0, dp(4), 0, 0)
            maxLines = 4
            ellipsize = TextUtils.TruncateAt.END
        }
        card.addView(name)
        card.addView(text)

        @Suppress("DEPRECATION")
        val type = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            WindowManager.LayoutParams.TYPE_APPLICATION_OVERLAY
        } else {
            WindowManager.LayoutParams.TYPE_PHONE
        }
        val lp = WindowManager.LayoutParams(
            WindowManager.LayoutParams.MATCH_PARENT,
            WindowManager.LayoutParams.WRAP_CONTENT,
            type,
            WindowManager.LayoutParams.FLAG_NOT_FOCUSABLE or
                WindowManager.LayoutParams.FLAG_NOT_TOUCH_MODAL,
            PixelFormat.TRANSLUCENT
        ).apply {
            gravity = Gravity.TOP
            x = 0
            y = dp(48)
            horizontalMargin = 0f
        }
        val wrap = LinearLayout(ctx).apply {
            setPadding(dp(12), 0, dp(12), dp(8))
            addView(card, LinearLayout.LayoutParams(
                LinearLayout.LayoutParams.MATCH_PARENT,
                LinearLayout.LayoutParams.WRAP_CONTENT
            ))
        }
        return try {
            wm.addView(wrap, lp)
            view = wrap
            nameView = name
            textView = text
            true
        } catch (_: Exception) {
            false
        }
    }

    private fun open() {
        remove()
        val intent = ctx.packageManager.getLaunchIntentForPackage(ctx.packageName) ?: return
        intent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_REORDER_TO_FRONT)
        ctx.startActivity(intent)
    }

    companion object {
        private const val SHOW_MS = 10_000L
    }
}
