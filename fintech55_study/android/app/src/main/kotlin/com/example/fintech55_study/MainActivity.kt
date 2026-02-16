package com.example.fintech_study

import android.app.KeyguardManager
import android.content.Context
import android.os.Build
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity: FlutterActivity() {
  private val CHANNEL = "com.fintech.study/risk"

  override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
    super.configureFlutterEngine(flutterEngine)

    MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL)
      .setMethodCallHandler { call, result ->
        when (call.method) {
          "getSignals" -> {
            val km = getSystemService(Context.KEYGUARD_SERVICE) as KeyguardManager
            val isDeviceSecure = km.isDeviceSecure

            val map = hashMapOf<String, Any>(
              "platform" to "android",
              "sdkInt" to Build.VERSION.SDK_INT,
              "release" to Build.VERSION.RELEASE,
              "isDeviceSecure" to isDeviceSecure
            )
            result.success(map)
          }
          else -> result.notImplemented()
        }
      }
  }
}
