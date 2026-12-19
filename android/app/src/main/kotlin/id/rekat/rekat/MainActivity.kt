package id.rekat.rekat

import android.Manifest
import android.content.Intent
import android.content.pm.PackageManager
import android.net.Uri
import android.provider.OpenableColumns
import android.provider.Settings
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.ByteArrayOutputStream

class MainActivity : FlutterActivity() {
    private var pendingPermission: MethodChannel.Result? = null
    private val locationRequest = 2301
    private var pendingProfilePhoto: MethodChannel.Result? = null
    private val profilePhotoRequest = 2302
    private val profilePhotoTypes = arrayOf("image/png", "image/jpeg", "image/webp")
    private val permissions = arrayOf(Manifest.permission.ACCESS_FINE_LOCATION, Manifest.permission.ACCESS_COARSE_LOCATION)

    private fun locationStatus(): String {
        if (checkSelfPermission(permissions[0]) == PackageManager.PERMISSION_GRANTED) return "precise"
        if (checkSelfPermission(permissions[1]) == PackageManager.PERMISSION_GRANTED) return "approximate"
        val requested = getPreferences(MODE_PRIVATE).getBoolean("locationRequested", false)
        return if (requested && permissions.none { shouldShowRequestPermissionRationale(it) }) "blocked" else "denied"
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "id.rekat/profile_media")
            .setMethodCallHandler { call, result ->
                if (call.method == "pick") pickProfilePhoto(result) else result.notImplemented()
            }
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "id.rekat/permissions")
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "status" -> result.success(locationStatus())
                    "settings" -> {
                        startActivity(Intent(Settings.ACTION_APPLICATION_DETAILS_SETTINGS, Uri.parse("package:$packageName")))
                        result.success(null)
                    }
                    "request" -> {
                        val status = locationStatus()
                        if (status != "denied") {
                            result.success(status)
                        } else if (pendingPermission != null) {
                            result.error("BUSY", "Permintaan izin masih berlangsung.", null)
                        } else {
                            pendingPermission = result
                            getPreferences(MODE_PRIVATE).edit().putBoolean("locationRequested", true).apply()
                            requestPermissions(permissions, locationRequest)
                        }
                    }
                    else -> result.notImplemented()
                }
            }
    }

    private fun pickProfilePhoto(result: MethodChannel.Result) {
        if (pendingProfilePhoto != null) {
            result.error("BUSY", "Pemilih foto sedang terbuka.", null)
            return
        }
        val intent = Intent(Intent.ACTION_OPEN_DOCUMENT).apply {
            addCategory(Intent.CATEGORY_OPENABLE)
            type = "image/*"
            putExtra(Intent.EXTRA_MIME_TYPES, profilePhotoTypes)
        }
        pendingProfilePhoto = result
        try {
            startActivityForResult(intent, profilePhotoRequest)
        } catch (_: android.content.ActivityNotFoundException) {
            pendingProfilePhoto = null
            result.error("NO_PICKER", "Pemilih foto tidak tersedia.", null)
        }
    }

    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        super.onActivityResult(requestCode, resultCode, data)
        if (requestCode != profilePhotoRequest) return
        val result = pendingProfilePhoto ?: return
        pendingProfilePhoto = null
        val uri = data?.data
        if (resultCode != RESULT_OK || uri == null) {
            result.success(null)
            return
        }
        Thread {
            try {
                if (contentResolver.getType(uri) !in profilePhotoTypes) {
                    result.error("FORMAT", "Pilih foto berformat PNG, JPG, atau WebP.", null)
                    return@Thread
                }
                val name = contentResolver.query(
                    uri, arrayOf(OpenableColumns.DISPLAY_NAME), null, null, null
                )?.use { cursor ->
                    if (cursor.moveToFirst()) cursor.getString(0) else null
                } ?: "Foto profil"
                val bytes = contentResolver.openInputStream(uri)?.use { stream ->
                    val output = ByteArrayOutputStream()
                    val buffer = ByteArray(8192)
                    var count = stream.read(buffer)
                    while (count != -1) {
                        if (output.size() + count > 5 * 1024 * 1024) {
                            result.error("SIZE", "Ukuran foto maksimal 5 MB.", null)
                            return@Thread
                        }
                        output.write(buffer, 0, count)
                        count = stream.read(buffer)
                    }
                    output.toByteArray()
                } ?: throw java.io.IOException("Photo cannot be opened")
                result.success(mapOf("name" to name, "bytes" to bytes))
            } catch (_: Exception) {
                result.error("READ_FAILED", "Foto tidak bisa dibuka.", null)
            }
        }.start()
    }

    override fun onRequestPermissionsResult(requestCode: Int, names: Array<out String>, results: IntArray) {
        super.onRequestPermissionsResult(requestCode, names, results)
        if (requestCode == locationRequest) {
            pendingPermission?.success(locationStatus())
            pendingPermission = null
        }
    }
}
