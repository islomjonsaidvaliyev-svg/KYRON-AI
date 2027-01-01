package com.kyronai.kyron_ai

import android.app.Service
import android.content.Intent
import android.graphics.PixelFormat
import android.graphics.drawable.GradientDrawable
import android.os.Build
import android.os.IBinder
import android.view.Gravity
import android.view.MotionEvent
import android.view.View
import android.view.WindowManager
import android.widget.TextView
import android.content.Context

class IslandOverlayService : Service() {
    companion object {
        @Volatile var isRunning: Boolean = false
    }
    private var windowManager: WindowManager? = null
    private var islandView: View? = null
    private var params: WindowManager.LayoutParams? = null

    override fun onBind(intent: Intent?): IBinder? = null

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        if (islandView == null) showIsland()
        return START_NOT_STICKY
    }

    private fun showIsland() {
        if (Build.VERSION.SDK_INT >= 23 && !android.provider.Settings.canDrawOverlays(this)) {
            stopSelf()
            return
        }
        windowManager = getSystemService(Context.WINDOW_SERVICE) as WindowManager
        val capsule = TextView(this).apply {
            text = "✦  KYRON  •  LIVE"
            textSize = 12f
            setTextColor(android.graphics.Color.WHITE)
            setPadding(42, 24, 42, 24)
            gravity = Gravity.CENTER
            background = GradientDrawable().apply {
                setColor(android.graphics.Color.rgb(19, 15, 26))
                cornerRadius = 90f
                setStroke(2, android.graphics.Color.rgb(155, 48, 255))
            }
            elevation = 18f
            contentDescription = "KYRON Live Island. Tap to open KYRON."
        }
        val overlayType = if (Build.VERSION.SDK_INT >= 26) {
            WindowManager.LayoutParams.TYPE_APPLICATION_OVERLAY
        } else {
            @Suppress("DEPRECATION")
            WindowManager.LayoutParams.TYPE_PHONE
        }
        val layout = WindowManager.LayoutParams(
            WindowManager.LayoutParams.WRAP_CONTENT,
            WindowManager.LayoutParams.WRAP_CONTENT,
            overlayType,
            WindowManager.LayoutParams.FLAG_NOT_FOCUSABLE or WindowManager.LayoutParams.FLAG_LAYOUT_IN_SCREEN,
            PixelFormat.TRANSLUCENT
        ).apply {
            gravity = Gravity.TOP or Gravity.END
            x = 18
            y = 110
        }
        var downX = 0f
        var downY = 0f
        var startX = 0
        var startY = 0
        var moved = false
        capsule.setOnTouchListener { _, event ->
            when (event.action) {
                MotionEvent.ACTION_DOWN -> {
                    downX = event.rawX
                    downY = event.rawY
                    startX = layout.x
                    startY = layout.y
                    moved = false
                    true
                }
                MotionEvent.ACTION_MOVE -> {
                    val dx = (event.rawX - downX).toInt()
                    val dy = (event.rawY - downY).toInt()
                    if (kotlin.math.abs(dx) > 8 || kotlin.math.abs(dy) > 8) moved = true
                    layout.x = (startX - dx).coerceAtLeast(0)
                    layout.y = (startY + dy).coerceAtLeast(0)
                    windowManager?.updateViewLayout(capsule, layout)
                    true
                }
                MotionEvent.ACTION_UP -> {
                    if (!moved) {
                        val launch = packageManager.getLaunchIntentForPackage(packageName)
                        launch?.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_SINGLE_TOP)
                        if (launch != null) startActivity(launch)
                    }
                    true
                }
                else -> true
            }
        }
        try {
            windowManager?.addView(capsule, layout)
            islandView = capsule
            params = layout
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
        isRunning = false
        params = null
        windowManager = null
        super.onDestroy()
    }
}
