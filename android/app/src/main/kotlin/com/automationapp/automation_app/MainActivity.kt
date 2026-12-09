package com.automationapp.automation_app

import android.content.Intent
import android.net.Uri
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        // Opens a web link (a job post) in the browser or in the LinkedIn / Naukri app.
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "automation_app/links").setMethodCallHandler { call, result ->
            if (call.method == "open") {
                val url = call.argument<String>("url") ?: ""
                if (!url.startsWith("https://") && !url.startsWith("http://")) {
                    result.success(false)
                } else {
                    try {
                        startActivity(Intent(Intent.ACTION_VIEW, Uri.parse(url)).addFlags(Intent.FLAG_ACTIVITY_NEW_TASK))
                        result.success(true)
                    } catch (e: Exception) {
                        result.success(false)
                    }
                }
            } else {
                result.notImplemented()
            }
        }
    }
}
