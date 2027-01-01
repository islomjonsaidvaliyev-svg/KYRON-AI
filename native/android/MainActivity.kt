package com.kyronai.kyron_ai

import android.content.Intent
import android.net.Uri
import android.graphics.BitmapFactory
import com.google.mlkit.vision.common.InputImage
import com.google.mlkit.vision.text.TextRecognition
import com.google.mlkit.vision.text.latin.TextRecognizerOptions
import android.net.ConnectivityManager
import android.net.NetworkCapabilities
import android.provider.Settings
import android.media.projection.MediaProjectionManager
import android.os.Build
import androidx.core.content.ContextCompat
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private val channelName = "kyron/live_capture"
    private val captureRequestCode = 7315
    private var pendingStart: MethodChannel.Result? = null
    private var methodChannel: MethodChannel? = null
    private var networkChannel: MethodChannel? = null

    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        super.onActivityResult(requestCode, resultCode, data)
        if (requestCode != captureRequestCode) return
        val callback = pendingStart
        pendingStart = null
        if (resultCode == RESULT_OK && data != null) {
            val intent = Intent(this, ScreenCaptureService::class.java).apply {
                action = ScreenCaptureService.ACTION_START
                putExtra(ScreenCaptureService.EXTRA_RESULT_CODE, resultCode)
                putExtra(ScreenCaptureService.EXTRA_DATA, data)
            }
            try {
                ContextCompat.startForegroundService(this, intent)
                callback?.success(true)
            } catch (error: Exception) {
                callback?.error("CAPTURE_START_FAILED", error.message, null)
            }
        } else {
            callback?.success(false)
        }
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        methodChannel = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, channelName)
        networkChannel = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "kyron/network")
        networkChannel?.setMethodCallHandler { call, result ->
            when (call.method) {
                "getNetworkStatus" -> result.success(readNetworkStatus())
                else -> result.notImplemented()
            }
        }
        methodChannel?.setMethodCallHandler { call, result ->
            when (call.method) {
                "getNetworkStatus" -> result.success(readNetworkStatus())
                "startCapture" -> {
                    if (ScreenCaptureService.isActive) {
                        result.success(true)
                    } else if (pendingStart != null) {
                        result.error("REQUEST_PENDING", "Screen permission request is already open", null)
                    } else {
                        pendingStart = result
                        val manager = getSystemService(MEDIA_PROJECTION_SERVICE) as MediaProjectionManager
                        try {
                            @Suppress("DEPRECATION")
                            startActivityForResult(manager.createScreenCaptureIntent(), captureRequestCode)
                        } catch (error: Exception) {
                            pendingStart = null
                            result.error("CAPTURE_PERMISSION_FAILED", error.message, null)
                        }
                    }
                }
                "stopCapture" -> {
                    startService(Intent(this, ScreenCaptureService::class.java).apply {
                        action = ScreenCaptureService.ACTION_STOP
                    })
                    result.success(true)
                }
                "getStatus" -> result.success(ScreenCaptureService.isActive)
                "hasOverlayPermission" -> result.success(Build.VERSION.SDK_INT < 23 || Settings.canDrawOverlays(this))
                "getOverlayStatus" -> result.success(IslandOverlayService.isRunning && (Build.VERSION.SDK_INT < 23 || Settings.canDrawOverlays(this)))
                "requestOverlayPermission" -> {
                    if (Build.VERSION.SDK_INT < 23 || Settings.canDrawOverlays(this)) {
                        result.success(true)
                    } else {
                        startActivity(Intent(Settings.ACTION_MANAGE_OVERLAY_PERMISSION, Uri.parse("package:$packageName")))
                        result.success(false)
                    }
                }
                "startIslandOverlay" -> {
                    if (Build.VERSION.SDK_INT >= 23 && !Settings.canDrawOverlays(this)) {
                        result.success(false)
                    } else {
                        startService(Intent(this, IslandOverlayService::class.java))
                        result.success(true)
                    }
                }
                "stopIslandOverlay" -> {
                    result.success(stopService(Intent(this, IslandOverlayService::class.java)))
                }
                "getLatestFrame" -> result.success(ScreenCaptureService.latestFrame)
                "recognizeLatestFrame" -> {
                    val bytes = ScreenCaptureService.latestFrame
                    if (bytes == null) {
                        result.error("NO_FRAME", "Avval ekran sessiyasini boshlang va kadr kelishini kuting.", null)
                    } else {
                        val bitmap = BitmapFactory.decodeByteArray(bytes, 0, bytes.size)
                        if (bitmap == null) {
                            result.error("FRAME_DECODE_FAILED", "Ekran kadri o‘qilmadi.", null)
                        } else {
                            val recognizer = TextRecognition.getClient(TextRecognizerOptions.DEFAULT_OPTIONS)
                            recognizer.process(InputImage.fromBitmap(bitmap, 0))
                                .addOnSuccessListener { visionText ->
                                    result.success(visionText.text)
                                }
                                .addOnFailureListener { error ->
                                    result.error("OCR_FAILED", error.localizedMessage, null)
                                }
                                .addOnCompleteListener {
                                    recognizer.close()
                                    bitmap.recycle()
                                }
                        }
                    }
                }
                else -> result.notImplemented()
            }
        }
    }

    private fun readNetworkStatus(): Map<String, Any> {
        val manager = getSystemService(CONNECTIVITY_SERVICE) as ConnectivityManager
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
            val network = manager.activeNetwork
            val capabilities = network?.let { manager.getNetworkCapabilities(it) }
            val validated = capabilities?.hasCapability(NetworkCapabilities.NET_CAPABILITY_INTERNET) == true &&
                capabilities.hasCapability(NetworkCapabilities.NET_CAPABILITY_VALIDATED)
            val transport = when {
                capabilities == null -> "none"
                capabilities.hasTransport(NetworkCapabilities.TRANSPORT_WIFI) -> "wifi"
                capabilities.hasTransport(NetworkCapabilities.TRANSPORT_CELLULAR) -> "mobile"
                capabilities.hasTransport(NetworkCapabilities.TRANSPORT_ETHERNET) -> "ethernet"
                capabilities.hasTransport(NetworkCapabilities.TRANSPORT_VPN) -> "vpn"
                else -> "other"
            }
            return mapOf(
                "validated" to validated,
                "transport" to transport,
                "metered" to manager.isActiveNetworkMetered
            )
        }
        @Suppress("DEPRECATION")
        val connected = manager.activeNetworkInfo?.isConnected == true
        return mapOf(
            "validated" to connected,
            "transport" to "legacy",
            "metered" to manager.isActiveNetworkMetered
        )
    }

    override fun onDestroy() {
        pendingStart?.success(false)
        pendingStart = null
        methodChannel?.setMethodCallHandler(null)
        networkChannel?.setMethodCallHandler(null)
        super.onDestroy()
    }
}
