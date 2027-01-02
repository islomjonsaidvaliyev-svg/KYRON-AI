package com.kyronai.kyron_ai

import android.app.Service
import android.content.Context
import android.content.Intent
import android.graphics.Color
import android.graphics.PixelFormat
import android.graphics.drawable.GradientDrawable
import android.os.Build
import android.os.IBinder
import android.provider.Settings
import android.view.Gravity
import android.view.View
import android.view.WindowManager
import android.widget.LinearLayout
import android.widget.TextView

/**
 * Compact Dynamic-Island-style overlay for devices with a centered punch-hole camera.
 * The overlay is user-started and requires Android's "display over other apps" permission.
 */
class IslandOverlayService : Service() {
    companion object {
        @Volatile var isRunning: Boolean = false
    }

    private var windowManager: WindowManager? = null
    private var islandView: View? = null
    private var layoutParams: WindowManager.LayoutParams? = null
    private var expanded = false

    override fun onBind(intent: Intent?): IBinder? = null

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        if (islandView == null) showIsland()
        return START_NOT_STICKY
    }

    private fun dp(value: Int): Int =
        (value * resources.displayMetrics.density).toInt()

    private fun pillBackground(expanded: Boolean): GradientDrawable =
        GradientDrawable().apply {
            setColor(Color.rgb(8, 7, 11))
            cornerRadius = dp(if (expanded) 25 else 28).toFloat()
            setStroke(dp(1), Color.rgb(112, 55, 160))
        }

    private fun makeText(
        value: String,
        size: Float,
        color: Int,
        bold: Boolean = false
    ) = TextView(this).apply {
        text = value
        textSize = size
        setTextColor(color)
        if (bold) setTypeface(typeface, android.graphics.Typeface.BOLD)
        gravity = Gravity.CENTER
        includeFontPadding = false
    }

    private fun showIsland() {
        if (Build.VERSION.SDK_INT >= 23 && !Settings.canDrawOverlays(this)) {
            stopSelf()
            return
        }

        windowManager = getSystemService(Context.WINDOW_SERVICE) as WindowManager

        val root = LinearLayout(this).apply {
            orientation = LinearLayout.VERTICAL
            gravity = Gravity.CENTER
            setPadding(dp(12), dp(7), dp(12), dp(7))
            background = pillBackground(false)
            elevation = dp(12).toFloat()
            contentDescription = "KYRON mini Dynamic Island. Tap to expand."
        }

        val topRow = LinearLayout(this).apply {
            orientation = LinearLayout.HORIZONTAL
            gravity = Gravity.CENTER
        }
        val orb = makeText("✦", 15f, Color.rgb(216, 181, 255), true)
        val name = makeText("KYRON", 10f, Color.WHITE, true).apply {
            letterSpacing = .12f
        }
        val dot = View(this).apply {
            background = GradientDrawable().apply {
                shape = GradientDrawable.OVAL
                setColor(Color.rgb(104, 214, 164))
            }
        }
        topRow.addView(orb, LinearLayout.LayoutParams(dp(20), dp(20)))
        topRow.addView(name, LinearLayout.LayoutParams(dp(62), dp(20)))
        topRow.addView(dot, LinearLayout.LayoutParams(dp(6), dp(6)))
        root.addView(topRow)

        val details = makeText(
            "VOICE     •     CHAT     •     MONITOR",
            9f,
            Color.rgb(210, 190, 228)
        ).apply {
            visibility = View.GONE
            setPadding(0, dp(13), 0, dp(4))
        }
        root.addView(details, LinearLayout.LayoutParams(
            LinearLayout.LayoutParams.MATCH_PARENT,
            LinearLayout.LayoutParams.WRAP_CONTENT
        ))

        val overlayType = if (Build.VERSION.SDK_INT >= 26) {
            WindowManager.LayoutParams.TYPE_APPLICATION_OVERLAY
        } else {
            @Suppress("DEPRECATION")
            WindowManager.LayoutParams.TYPE_PHONE
        }

        val params = WindowManager.LayoutParams(
            dp(116),
            dp(34),
            overlayType,
            WindowManager.LayoutParams.FLAG_NOT_FOCUSABLE or
                WindowManager.LayoutParams.FLAG_LAYOUT_IN_SCREEN or
                WindowManager.LayoutParams.FLAG_NOT_TOUCH_MODAL,
            PixelFormat.TRANSLUCENT
        ).apply {
            gravity = Gravity.TOP or Gravity.CENTER_HORIZONTAL
            x = 0
            y = dp(2)
            if (Build.VERSION.SDK_INT >= 28) {
                layoutInDisplayCutoutMode =
                    WindowManager.LayoutParams.LAYOUT_IN_DISPLAY_CUTOUT_MODE_SHORT_EDGES
            }
        }

        root.setOnClickListener {
            if (!expanded) {
                expanded = true
                details.visibility = View.VISIBLE
                root.background = pillBackground(true)
                root.contentDescription = "KYRON expanded controls. Tap to open the app."
                params.width = dp(246)
                params.height = dp(78)
                windowManager?.updateViewLayout(root, params)
            } else {
                val launch = packageManager.getLaunchIntentForPackage(packageName)
                launch?.addFlags(
                    Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_SINGLE_TOP
                )
                if (launch != null) startActivity(launch)
            }
        }

        try {
            windowManager?.addView(root, params)
            islandView = root
            layoutParams = params
            isRunning = true
        } catch (_: Exception) {
            stopSelf()
        }
    }

    override fun onDestroy() {
        try {
            islandView?.let { windowManager?.removeView(it) }
        } catch (_: Exception) {
        }
        islandView = null
        layoutParams = null
        windowManager = null
        expanded = false
        isRunning = false
        super.onDestroy()
    }
}
