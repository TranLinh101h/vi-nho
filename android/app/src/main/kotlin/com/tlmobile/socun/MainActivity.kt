package com.tlmobile.socun

import android.app.Activity
import android.content.ActivityNotFoundException
import android.content.Intent
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.File

class MainActivity : FlutterActivity() {
    private var pendingResult: MethodChannel.Result? = null
    private var exportFile: File? = null

    override fun onNewIntent(intent: Intent) {
        // A restored task can receive the widget intent before Dart starts listening.
        setIntent(intent)
        super.onNewIntent(intent)
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "com.tlmobile.socun/documents")
            .setMethodCallHandler { call, result ->
                if (pendingResult != null) {
                    result.error("busy", "Đang chọn tệp khác", null)
                    return@setMethodCallHandler
                }

                when (call.method) {
                    "openBackup" -> openDocument(Intent(Intent.ACTION_OPEN_DOCUMENT).apply {
                        addCategory(Intent.CATEGORY_OPENABLE)
                        // Some file managers classify JSON as plain text or octet-stream.
                        type = "*/*"
                    }, openBackup, result)
                    "saveBackup" -> {
                        val source = call.argument<String>("source")
                        if (source == null) {
                            result.error("invalid_source", "Thiếu bản sao", null)
                            return@setMethodCallHandler
                        }
                        exportFile = File(source)
                        openDocument(Intent(Intent.ACTION_CREATE_DOCUMENT).apply {
                            addCategory(Intent.CATEGORY_OPENABLE)
                            type = "application/json"
                            putExtra(Intent.EXTRA_TITLE, call.argument<String>("fileName"))
                        }, saveBackup, result)
                    }
                    else -> result.notImplemented()
                }
            }
    }

    private fun openDocument(intent: Intent, request: Int, result: MethodChannel.Result) {
        pendingResult = result
        try {
            startActivityForResult(intent, request)
        } catch (_: ActivityNotFoundException) {
            pendingResult = null
            exportFile = null
            result.error("unavailable", "Thiết bị chưa có trình chọn tệp", null)
        }
    }

    @Deprecated("Uses the FlutterActivity activity-result callback")
    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        super.onActivityResult(requestCode, resultCode, data)
        if (requestCode != openBackup && requestCode != saveBackup) return
        val result = pendingResult ?: return
        val source = exportFile
        pendingResult = null
        exportFile = null
        val uri = data?.data
        if (resultCode != Activity.RESULT_OK || uri == null) {
            result.success(null)
            return
        }

        Thread {
            var tempFile: File? = null
            try {
                val value = if (requestCode == openBackup) {
                    val target = File.createTempFile("socun-import-", ".json", cacheDir)
                    tempFile = target
                    val input = contentResolver.openInputStream(uri) ?: error("Không đọc được tệp")
                    input.use { stream ->
                        target.outputStream().use { output ->
                            val buffer = ByteArray(65536)
                            var total = 0L
                            while (true) {
                                val count = stream.read(buffer)
                                if (count < 0) break
                                total += count
                                if (total > maxBackupBytes) throw IllegalArgumentException("Tệp vượt quá 128 MB")
                                output.write(buffer, 0, count)
                            }
                        }
                    }
                    target.path
                } else {
                    val output = contentResolver.openOutputStream(uri, "wt") ?: error("Không ghi được tệp")
                    output.use { destination ->
                        checkNotNull(source).inputStream().use { it.copyTo(destination) }
                    }
                    true
                }
                runOnUiThread { result.success(value) }
            } catch (error: Exception) {
                tempFile?.delete()
                val code = if (error is IllegalArgumentException) "invalid_backup" else "backup_io"
                runOnUiThread { result.error(code, error.message, null) }
            }
        }.start()
    }

    companion object {
        private const val openBackup = 4101
        private const val saveBackup = 4102
        private const val maxBackupBytes = 128L * 1024L * 1024L
    }
}
