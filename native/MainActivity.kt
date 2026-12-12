package com.nainom.app

import android.Manifest
import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.content.Intent
import android.content.Context
import android.content.pm.PackageManager
import android.os.Build
import android.provider.Settings
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity: FlutterActivity() {
    private val channelId = "nainom_test"
    private fun manager() = getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
    private fun createChannel() {
        if (Build.VERSION.SDK_INT >= 26) {
            manager().createNotificationChannel(NotificationChannel(channelId, "Nainom test notifications", NotificationManager.IMPORTANCE_DEFAULT))
        }
    }
    private fun enabled(): Boolean {
        if (Build.VERSION.SDK_INT >= 33 && checkSelfPermission(Manifest.permission.POST_NOTIFICATIONS) != PackageManager.PERMISSION_GRANTED) return false
        if (Build.VERSION.SDK_INT >= 24 && !manager().areNotificationsEnabled()) return false
        if (Build.VERSION.SDK_INT >= 26 && manager().getNotificationChannel(channelId)?.importance == NotificationManager.IMPORTANCE_NONE) return false
        return true
    }
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        createChannel()
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "com.nainom.app/time").setMethodCallHandler { call, result ->
            try {
                when(call.method) {
                    "enabled" -> result.success(enabled())
                    "remindersEnabled" -> result.success(ReminderStore.enabled(this))
                    "enableReminders" -> result.success(enabled() && ReminderStore.configure(this,call.arguments as String,true))
                    "disableReminders" -> result.success(ReminderStore.configure(this,"[]",false))
                    "syncIfEnabled" -> result.success(!ReminderStore.enabled(this) || ReminderStore.configure(this,call.arguments as String,true))
                    "permission" -> {
                        if (Build.VERSION.SDK_INT >= 33 && checkSelfPermission(Manifest.permission.POST_NOTIFICATIONS) != PackageManager.PERMISSION_GRANTED) {
                            requestPermissions(arrayOf(Manifest.permission.POST_NOTIFICATIONS), 401)
                        } else {
                            val intent=Intent(Settings.ACTION_APP_NOTIFICATION_SETTINGS)
                            intent.putExtra(Settings.EXTRA_APP_PACKAGE,packageName)
                            startActivity(intent)
                        }
                        result.success(true)
                    }
                    "test" -> {
                        if (!enabled()) { result.success(false) }
                        else {
                            val builder=if(Build.VERSION.SDK_INT>=26) Notification.Builder(this,channelId) else Notification.Builder(this)
                            val notification=builder.setSmallIcon(android.R.drawable.ic_dialog_info).setContentTitle("Nainom test").setContentText("Notification test only. Not a medication reminder.").setAutoCancel(true).build()
                            manager().notify(401,notification)
                            result.success(true)
                        }
                    }
                    else -> result.notImplemented()
                }
            } catch (e: Exception) { result.error("TIME_CORE", "Android notification action failed", null) }
        }
    }
}
