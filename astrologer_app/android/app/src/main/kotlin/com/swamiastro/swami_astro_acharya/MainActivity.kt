package com.swamiastro.swami_astro_acharya

import android.Manifest
import android.content.Context
import android.content.pm.PackageManager
import android.media.AudioManager
import android.net.ConnectivityManager
import android.net.NetworkCapabilities
import androidx.core.app.ActivityCompat
import androidx.core.content.ContextCompat
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private val channelName = "com.swamiastro.astrologer/rtc"
    private val permissionRequestCode = 9501
    private var pendingPermissionResult: MethodChannel.Result? = null
    private var pendingNeedCamera: Boolean = false

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, channelName)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "requestMediaPermissions" -> {
                        val needCamera = call.argument<Boolean>("video") ?: false
                        handleMediaPermissions(needCamera, result)
                    }
                    "setSpeakerphone" -> {
                        val enabled = call.argument<Boolean>("enabled") ?: false
                        val audioManager = getSystemService(Context.AUDIO_SERVICE) as? AudioManager
                        audioManager?.mode = AudioManager.MODE_IN_COMMUNICATION
                        audioManager?.isSpeakerphoneOn = enabled
                        result.success(true)
                    }
                    "setMicrophoneMuted" -> {
                        val muted = call.argument<Boolean>("muted") ?: false
                        val audioManager = getSystemService(Context.AUDIO_SERVICE) as? AudioManager
                        audioManager?.isMicrophoneMute = muted
                        result.success(true)
                    }
                    "checkNetwork" -> {
                        result.success(hasNetworkConnection())
                    }
                    else -> result.notImplemented()
                }
            }
    }

    private fun handleMediaPermissions(needCamera: Boolean, result: MethodChannel.Result) {
        val micGranted = ContextCompat.checkSelfPermission(
            this, Manifest.permission.RECORD_AUDIO
        ) == PackageManager.PERMISSION_GRANTED
        val camGranted = !needCamera || ContextCompat.checkSelfPermission(
            this, Manifest.permission.CAMERA
        ) == PackageManager.PERMISSION_GRANTED

        if (micGranted && camGranted) {
            result.success(mapOf("granted" to true, "microphone" to true, "camera" to camGranted))
            return
        }

        val toRequest = mutableListOf<String>()
        if (!micGranted) toRequest.add(Manifest.permission.RECORD_AUDIO)
        if (needCamera && !camGranted) toRequest.add(Manifest.permission.CAMERA)

        pendingPermissionResult = result
        pendingNeedCamera = needCamera
        ActivityCompat.requestPermissions(this, toRequest.toTypedArray(), permissionRequestCode)
    }

    override fun onRequestPermissionsResult(
        requestCode: Int,
        permissions: Array<out String>,
        grantResults: IntArray
    ) {
        super.onRequestPermissionsResult(requestCode, permissions, grantResults)
        if (requestCode == permissionRequestCode && pendingPermissionResult != null) {
            val micOk = ContextCompat.checkSelfPermission(
                this, Manifest.permission.RECORD_AUDIO
            ) == PackageManager.PERMISSION_GRANTED
            val camOk = !pendingNeedCamera || ContextCompat.checkSelfPermission(
                this, Manifest.permission.CAMERA
            ) == PackageManager.PERMISSION_GRANTED

            pendingPermissionResult?.success(
                mapOf(
                    "granted" to (micOk && camOk),
                    "microphone" to micOk,
                    "camera" to camOk
                )
            )
            pendingPermissionResult = null
        }
    }

    private fun hasNetworkConnection(): Boolean {
        val cm = getSystemService(Context.CONNECTIVITY_SERVICE) as? ConnectivityManager ?: return false
        val network = cm.activeNetwork ?: return false
        val caps = cm.getNetworkCapabilities(network) ?: return false
        return caps.hasCapability(NetworkCapabilities.NET_CAPABILITY_INTERNET)
    }
}
