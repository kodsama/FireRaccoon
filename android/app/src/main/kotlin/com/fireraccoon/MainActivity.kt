package com.fireraccoon

import android.content.ClipData
import android.content.ClipboardManager
import android.os.Build
import android.os.Bundle
import android.os.Handler
import android.os.Looper
import android.os.PersistableBundle
import android.view.WindowManager
import io.flutter.embedding.android.FlutterFragmentActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterFragmentActivity() {
    private val clipboard by lazy { getSystemService(CLIPBOARD_SERVICE) as ClipboardManager }
    private val handler = Handler(Looper.getMainLooper())

    /** The label of the secret on the clipboard whose time is up. */
    private var expiredLabel: String? = null

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        // The list of recent apps shows a picture of the last screen, balances
        // and all. Before Android 13 the only thing that keeps it out also
        // blocks screenshots.
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
            setRecentsScreenshotEnabled(false)
        } else {
            window.addFlags(WindowManager.LayoutParams.FLAG_SECURE)
        }
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "fireraccoon/clipboard")
            .setMethodCallHandler { call, result ->
                if (call.method == "copySecret") {
                    copySecret(call.argument<String>("text")!!, call.argument<Int>("seconds")!!)
                    result.success(null)
                } else {
                    result.notImplemented()
                }
            }
    }

    private fun copySecret(text: String, seconds: Int) {
        // Told apart by its label, so what it holds is never read.
        val label = "FireRaccoon ${System.nanoTime()}"
        val clip = ClipData.newPlainText(label, text)
        // ClipDescription.EXTRA_IS_SENSITIVE, which has a name only from
        // Android 13: keeps the key out of the preview of what was copied.
        clip.description.extras =
            PersistableBundle().apply { putBoolean("android.content.extra.IS_SENSITIVE", true) }
        clipboard.setPrimaryClip(clip)
        expiredLabel = null
        handler.postDelayed({
            expiredLabel = label
            clearExpired()
        }, seconds * 1000L)
    }

    /** Android shows the clipboard only to the app in front, so this waits for it. */
    private fun clearExpired() {
        val label = expiredLabel ?: return
        if (!hasWindowFocus()) return
        expiredLabel = null
        if (clipboard.primaryClipDescription?.label?.toString() != label) return
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.P) {
            clipboard.clearPrimaryClip()
        } else {
            clipboard.setPrimaryClip(ClipData.newPlainText("", ""))
        }
    }

    override fun onWindowFocusChanged(hasFocus: Boolean) {
        super.onWindowFocusChanged(hasFocus)
        if (hasFocus) clearExpired()
    }

    override fun onDestroy() {
        handler.removeCallbacksAndMessages(null)
        super.onDestroy()
    }
}
