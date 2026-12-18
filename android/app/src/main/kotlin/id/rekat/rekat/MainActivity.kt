package id.rekat.rekat

import android.Manifest
import android.content.Intent
import android.content.pm.PackageManager
import android.net.Uri
import android.provider.Settings
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private var pendingPermission: MethodChannel.Result? = null
    private val locationRequest = 2301
    private val permissions = arrayOf(Manifest.permission.ACCESS_FINE_LOCATION, Manifest.permission.ACCESS_COARSE_LOCATION)

    private fun locationStatus(): String {
        if (checkSelfPermission(permissions[0]) == PackageManager.PERMISSION_GRANTED) return "precise"
        if (checkSelfPermission(permissions[1]) == PackageManager.PERMISSION_GRANTED) return "approximate"
        val requested = getPreferences(MODE_PRIVATE).getBoolean("locationRequested", false)
        return if (requested && permissions.none { shouldShowRequestPermissionRationale(it) }) "blocked" else "denied"
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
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

    override fun onRequestPermissionsResult(requestCode: Int, names: Array<out String>, results: IntArray) {
        super.onRequestPermissionsResult(requestCode, names, results)
        if (requestCode == locationRequest) {
            pendingPermission?.success(locationStatus())
            pendingPermission = null
        }
    }
}
