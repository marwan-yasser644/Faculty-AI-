package com.example.ai_faculty_app

import android.app.UiModeManager
import android.os.Build
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    // The blue of the splash must not show when the keyboard opens or closes.
    override fun onFlutterUiDisplayed() {
        super.onFlutterUiDisplayed()
        window.setBackgroundDrawableResource(R.color.app_background)
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        // Android 12+ draws the splash before the app runs. Telling the system
        // the theme chosen in the app gives the next splash the same colors.
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "college/theme")
            .setMethodCallHandler { call, result ->
                if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
                    getSystemService(UiModeManager::class.java).setApplicationNightMode(
                        when (call.arguments) {
                            "light" -> UiModeManager.MODE_NIGHT_NO
                            "dark" -> UiModeManager.MODE_NIGHT_YES
                            else -> UiModeManager.MODE_NIGHT_AUTO
                        },
                    )
                }
                result.success(null)
            }
    }
}
