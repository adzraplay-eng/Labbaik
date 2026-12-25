package com.labbaik.app

import android.content.ActivityNotFoundException
import android.content.Intent
import android.net.Uri
import androidx.core.content.FileProvider
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.File

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        // Opens a material's web link in the browser or its own app.
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "labbaik/link")
            .setMethodCallHandler { call, result ->
                if (call.method == "openPdf") {
                    val name = call.argument<String>("name")
                    val bytes = call.argument<ByteArray>("bytes")
                    result.success(name != null && bytes != null && openPdf(name, bytes))
                    return@setMethodCallHandler
                }
                val url = call.arguments as? String
                if (call.method != "open" || url == null || !url.startsWith("https://")) {
                    result.success(false)
                } else {
                    try {
                        startActivity(Intent(Intent.ACTION_VIEW, Uri.parse(url)))
                        result.success(true)
                    } catch (_: ActivityNotFoundException) {
                        result.success(false)
                    }
                }
            }
    }

    // Writes the PDF to the app's cache and lends it to the phone's PDF app.
    private fun openPdf(name: String, bytes: ByteArray): Boolean {
        return try {
            val folder = File(cacheDir, "pdf").apply { mkdirs() }
            // Only a plain file name, never a path.
            val safe = File(name).name.replace(Regex("[^A-Za-z0-9._ -]"), "_")
            val file = File(folder, safe.ifBlank { "materi.pdf" })
            file.writeBytes(bytes)
            val uri = FileProvider.getUriForFile(this, "$packageName.files", file)
            startActivity(
                Intent(Intent.ACTION_VIEW)
                    .setDataAndType(uri, "application/pdf")
                    .addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION),
            )
            true
        } catch (_: Exception) {
            false
        }
    }
}
