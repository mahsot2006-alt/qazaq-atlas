package com.example.khanate_atlas

import android.content.ActivityNotFoundException
import android.content.Intent
import android.net.Uri
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        val reading = getSharedPreferences("atlas_reading", MODE_PRIVATE)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "qazaq_atlas/reading")
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "read" -> result.success(reading.all)
                    "write" -> {
                        val key = call.argument<String>("key")
                        val value = call.argument<Any>("value")
                        if (key == null) {
                            result.error("KEY", "Missing key", null)
                        } else {
                            val editor = reading.edit()
                            when (value) {
                                is Boolean -> editor.putBoolean(key, value)
                                is String -> editor.putString(key, value)
                                else -> editor.remove(key)
                            }
                            editor.apply()
                            result.success(null)
                        }
                    }
                    else -> result.notImplemented()
                }
            }
        val preferences = getSharedPreferences("atlas_preferences", MODE_PRIVATE)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "qazaq_atlas/preferences")
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "getTheme" -> result.success(preferences.getString("theme", "system"))
                    "setTheme" -> {
                        val value = call.arguments as? String
                        if (value !in listOf("system", "light", "dark")) {
                            result.error("INVALID_THEME", "Unknown theme", null)
                        } else {
                            preferences.edit().putString("theme", value).apply()
                            result.success(null)
                        }
                    }
                    else -> result.notImplemented()
                }
            }
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "qazaq_atlas/contact")
            .setMethodCallHandler { call, result ->
                if (call.method != "openEmail") {
                    result.notImplemented()
                } else {
                    val raw = call.arguments as? String
                    val uri = raw?.let { Uri.parse(it) }
                    if (uri == null || uri.scheme != "mailto") {
                        result.error("INVALID_URI", "A mailto address is required", null)
                    } else {
                        try {
                            startActivity(Intent(Intent.ACTION_SENDTO, uri))
                            result.success(true)
                        } catch (_: ActivityNotFoundException) {
                            result.success(false)
                        } catch (_: SecurityException) {
                            result.success(false)
                        }
                    }
                }
            }
    }
}
