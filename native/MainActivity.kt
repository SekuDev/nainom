package com.nainom.app

import android.Manifest
import android.app.AlarmManager
import android.net.Uri
import android.app.Activity
import com.google.mlkit.vision.common.InputImage
import com.google.mlkit.vision.text.TextRecognition
import com.google.mlkit.vision.text.latin.TextRecognizerOptions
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
    private var ocrResult: MethodChannel.Result? = null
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
    override fun onResume() {
        super.onResume()
        try { ReminderStore.rebuild(this) } catch(_:Exception) {}
    }
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        createChannel()
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "com.nainom.app/ocr").setMethodCallHandler { call, result ->
            if(call.method != "pickText") { result.notImplemented(); return@setMethodCallHandler }
            if(ocrResult != null) { result.error("BUSY", "An image is already being processed", null); return@setMethodCallHandler }
            try {
                ocrResult=result
                val intent=Intent(Intent.ACTION_OPEN_DOCUMENT).addCategory(Intent.CATEGORY_OPENABLE).setType("image/*").putExtra(Intent.EXTRA_LOCAL_ONLY,true)
                startActivityForResult(intent, 782)
            } catch(e:Exception) { ocrResult=null; result.error("PICK", "Could not open image picker", null) }
        }
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "com.nainom.app/time").setMethodCallHandler { call, result ->
            try {
                when(call.method) {
                    "enabled" -> result.success(enabled())
                    "remindersEnabled" -> result.success(ReminderStore.enabled(this))
                    "familyEnabled" -> result.success(ReminderStore.enabled(this,true))
                    "enableFamily" -> result.success(enabled() && ReminderStore.configure(this,call.arguments as String,true,true))
                    "disableFamily" -> result.success(ReminderStore.configure(this,"[]",false,true))
                    "syncFamily" -> result.success(!ReminderStore.enabled(this,true) || ReminderStore.configure(this,call.arguments as String,true,true))
                    "exactAvailable" -> result.success(ReminderStore.exactAvailable(this))
                    "requestExact" -> {
                        if(Build.VERSION.SDK_INT>=31 && !ReminderStore.exactAvailable(this)) {
                            startActivity(Intent(Settings.ACTION_REQUEST_SCHEDULE_EXACT_ALARM,Uri.parse("package:"+packageName)))
                        }
                        result.success(true)
                    }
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

    @Deprecated("Activity result bridge")
    override fun onActivityResult(requestCode:Int,resultCode:Int,data:Intent?) {
        super.onActivityResult(requestCode,resultCode,data)
        if(requestCode!=782)return
        val reply=ocrResult?:return
        val uri=data?.data
        if(resultCode!=Activity.RESULT_OK||uri==null){ocrResult=null;reply.success(null);return}
        val recognizer=TextRecognition.getClient(TextRecognizerOptions.DEFAULT_OPTIONS)
        try {
            val image=InputImage.fromFilePath(this,uri)
            recognizer.process(image)
                .addOnSuccessListener { reply.success(it.text.take(20000)) }
                .addOnFailureListener { reply.error("OCR","Text recognition failed",null) }
                .addOnCompleteListener { recognizer.close();ocrResult=null }
        }catch(e:Exception){recognizer.close();ocrResult=null;reply.error("OCR","Image could not be read",null)}
    }
}
