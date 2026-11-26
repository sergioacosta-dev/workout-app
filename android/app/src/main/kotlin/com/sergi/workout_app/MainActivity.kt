package com.sergi.workout_app

import android.media.AudioManager
import android.media.ToneGenerator
import android.view.WindowManager
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private var tone: ToneGenerator? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "workout_app/practice")
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "beep" -> try {
                        // Media volume, so the phone's volume keys control it.
                        val generator = tone
                            ?: ToneGenerator(AudioManager.STREAM_MUSIC, 80).also { tone = it }
                        generator.startTone(ToneGenerator.TONE_PROP_BEEP, 150)
                        result.success(null)
                    } catch (e: RuntimeException) {
                        result.error("beep_failed", e.message, null)
                    }
                    "keepAwake" -> {
                        if (call.arguments as? Boolean == true) {
                            window.addFlags(WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON)
                        } else {
                            window.clearFlags(WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON)
                        }
                        result.success(null)
                    }
                    else -> result.notImplemented()
                }
            }
    }

    override fun onDestroy() {
        tone?.release()
        tone = null
        super.onDestroy()
    }
}
