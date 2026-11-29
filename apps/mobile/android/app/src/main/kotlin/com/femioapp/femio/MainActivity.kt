// The app's only Android activity. It hosts Flutter and registers femio's native bridges:
// the assistant (ADR-078), so model calls stay in Kotlin and out of the Dart code; the
// share sheet (R10.2), so she can send her visit pack with the app she picks; the
// home-screen widget's two-string channel (R9.11); her documents' PDF pages and file
// sharing (R11.2); the screen protection that follows her app lock (SEC-1, ADR-083); and
// speech to text on the phone only (ADR-086); and on-device translation for the AI (ADR-087).
// None opens a network connection itself; ML Kit fetches a language file only on her tap.

package com.femioapp.femio

import android.content.Intent
import android.os.Build
import android.os.Bundle
import com.femioapp.femio.assistant.FemioAssistant
import com.femioapp.femio.files.FilesChannel
import com.femioapp.femio.lock.LockState
import com.femioapp.femio.lock.SecureScreenChannel
import com.femioapp.femio.speech.SpeechChannel
import com.femioapp.femio.translate.TranslateChannel
import com.femioapp.femio.widget.HomeWidgetChannel
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private var assistant: FemioAssistant? = null
    private var widget: HomeWidgetChannel? = null
    private var files: FilesChannel? = null
    private var secure: SecureScreenChannel? = null
    private var speech: SpeechChannel? = null
    private var translate: TranslateChannel? = null

    override fun onCreate(savedInstanceState: Bundle?) {
        // Before the first frame: with a PIN set, not even the launch picture may be captured
        // or kept in recent apps. Dart confirms or corrects the flag once her vault is read.
        SecureScreenChannel.apply(this, LockState.isOn(this) || LockState.isScreenHidden(this))
        super.onCreate(savedInstanceState)
    }

    override fun onResume() {
        super.onResume()
        // Back from the share sheet: a copy she shared more than a few minutes ago has had
        // its chance to be read, so it goes (SEC-15). The newest stays for a slow receiver.
        files?.clearStaleShares()
    }

    /** The installed version as "1.0.0 (9)": the version name, then the version code Play shows. */
    @Suppress("DEPRECATION")
    private fun versionLabel(): String {
        val info = packageManager.getPackageInfo(packageName, 0)
        val code = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.P) info.longVersionCode else info.versionCode.toLong()
        return "${info.versionName} ($code)"
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        assistant = FemioAssistant(applicationContext, flutterEngine.dartExecutor.binaryMessenger)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "femio/share").setMethodCallHandler { call, result ->
            // Settings → About shows the installed version; it is read here, not from a plugin.
            if (call.method == "version") return@setMethodCallHandler result.success(versionLabel())
            if (call.method != "text") return@setMethodCallHandler result.notImplemented()
            val text = call.argument<String>("text")
            if (text.isNullOrEmpty()) return@setMethodCallHandler result.error("no_text", null, null)
            val send = Intent(Intent.ACTION_SEND).apply {
                type = "text/plain"
                putExtra(Intent.EXTRA_TEXT, text)
                call.argument<String>("subject")?.let { putExtra(Intent.EXTRA_SUBJECT, it) }
                call.argument<String>("to")?.let { putExtra(Intent.EXTRA_EMAIL, arrayOf(it)) }
            }
            startActivity(Intent.createChooser(send, null))
            result.success(true)
        }
        widget = HomeWidgetChannel(applicationContext, flutterEngine.dartExecutor.binaryMessenger)
        files = FilesChannel(applicationContext, flutterEngine.dartExecutor.binaryMessenger) { startActivity(it) }
        secure = SecureScreenChannel(this, flutterEngine.dartExecutor.binaryMessenger)
        speech = SpeechChannel(this, flutterEngine.dartExecutor.binaryMessenger)
        translate = TranslateChannel(flutterEngine.dartExecutor.binaryMessenger)
    }

    override fun onRequestPermissionsResult(requestCode: Int, permissions: Array<out String>, grantResults: IntArray) {
        // Plugins (notifications) hear every answer through super; the mic answer is femio's own.
        super.onRequestPermissionsResult(requestCode, permissions, grantResults)
        speech?.onPermissionResult(requestCode, grantResults)
    }

    override fun cleanUpFlutterEngine(flutterEngine: FlutterEngine) {
        assistant?.dispose()
        assistant = null
        widget?.dispose()
        widget = null
        files?.dispose()
        files = null
        secure?.dispose()
        secure = null
        speech?.dispose()
        speech = null
        translate?.dispose()
        translate = null
        super.cleanUpFlutterEngine(flutterEngine)
    }
}
