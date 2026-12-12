package com.nainom.app

import android.Manifest
import android.app.AlarmManager
import android.app.KeyguardManager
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
import android.view.WindowManager
import java.util.concurrent.Executors
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity: FlutterActivity() {
    private var ocrResult: MethodChannel.Result? = null
    private var vaultResult: MethodChannel.Result? = null
    private var vaultTitle = ""
    private var transferResult:MethodChannel.Result?=null
    private var transferPassword=""
    private var transferRaw=""
    private var authResult:MethodChannel.Result?=null
    private var vaultProtected=false
    private var lockProtected=false
    private fun applyProtection(){if(vaultProtected||lockProtected)window.addFlags(WindowManager.LayoutParams.FLAG_SECURE)else window.clearFlags(WindowManager.LayoutParams.FLAG_SECURE)}
    private val vaultExecutor=Executors.newSingleThreadExecutor()
    private fun vaultWork(result:MethodChannel.Result,task:()->Any?){
        vaultExecutor.execute{try{val data=task();runOnUiThread{result.success(data)}}catch(e:Exception){runOnUiThread{result.error("VAULT","Document operation unavailable",null)}}}
    }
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
    override fun onDestroy(){
        vaultExecutor.shutdown()
        super.onDestroy()
    }
    override fun onResume() {
        super.onResume()
        try { ReminderStore.rebuild(this) } catch(_:Exception) {}
    }
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        createChannel()
        vaultExecutor.execute{DocumentVault.cleanTemporary(this)}
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger,"com.nainom.app/vault").setMethodCallHandler{call,result->
            try{when(call.method){
                "list"->vaultWork(result){DocumentVault.list(this)}
                "preview"->{val id=call.argument<String>("id")!!;val page=call.argument<Int>("page")?:0;vaultWork(result){DocumentVault.preview(this,id,page)}}
                "remove"->{val id=call.arguments as String;vaultWork(result){DocumentVault.remove(this,id);true}}
                "protect"->{vaultProtected=call.arguments==true;applyProtection();result.success(true)}
                "pick"->{
                    if(vaultResult!=null){result.error("BUSY","Document picker already open",null);return@setMethodCallHandler}
                    val title=call.arguments as String;require(title.isNotBlank()&&title.length<=80)
                    vaultTitle=title;vaultResult=result
                    try{startActivityForResult(Intent(Intent.ACTION_OPEN_DOCUMENT).addCategory(Intent.CATEGORY_OPENABLE).setType("*/*").putExtra(Intent.EXTRA_MIME_TYPES,arrayOf("image/jpeg","image/png","application/pdf")).putExtra(Intent.EXTRA_LOCAL_ONLY,true),783)}catch(e:Exception){vaultResult=null;throw e}
                }
                else->result.notImplemented()
            }}catch(e:Exception){result.error("VAULT","Document action unavailable",null)}
        }
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger,"com.nainom.app/lock").setMethodCallHandler{call,result->
            try{
                val keyguard=getSystemService(Context.KEYGUARD_SERVICE) as KeyguardManager
                when(call.method){
                    "available"->result.success(keyguard.isDeviceSecure)
                    "protect"->{lockProtected=call.arguments==true;applyProtection();result.success(true)}
                    "verify"->{
                        if(authResult!=null||!keyguard.isDeviceSecure){result.success(false);return@setMethodCallHandler}
                        val intent=keyguard.createConfirmDeviceCredentialIntent("Unlock Nainom","Confirm your Android device credential")
                        if(intent==null){result.success(false);return@setMethodCallHandler}
                        authResult=result
                        try{startActivityForResult(intent,786)}catch(e:Exception){authResult=null;throw e}
                    }
                    else->result.notImplemented()
                }
            }catch(e:Exception){result.error("LOCK","Device credential unavailable",null)}
        }
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger,"com.nainom.app/transfer").setMethodCallHandler{call,result->
            if(call.method!="export"&&call.method!="import"){result.notImplemented();return@setMethodCallHandler}
            if(Build.VERSION.SDK_INT<26||transferResult!=null){result.error("TRANSFER","Transfer unavailable",null);return@setMethodCallHandler}
            try{
                val pass=call.argument<String>("password")!!
                require(pass.length in 12..128)
                val raw=call.argument<String>("raw")?:""
                require(raw.length<=2*1024*1024)
                transferPassword=pass;transferRaw=raw;transferResult=result
                val export=call.method=="export"
                val intent=Intent(if(export)Intent.ACTION_CREATE_DOCUMENT else Intent.ACTION_OPEN_DOCUMENT)
                    .addCategory(Intent.CATEGORY_OPENABLE).setType(if(export)"application/octet-stream" else "*/*")
                    .putExtra(Intent.EXTRA_LOCAL_ONLY,true)
                if(export)intent.putExtra(Intent.EXTRA_TITLE,"nainom-sample.nainom")
                startActivityForResult(intent,if(export)784 else 785)
            }catch(e:Exception){transferPassword="";transferRaw="";transferResult=null;result.error("TRANSFER","Could not open file picker",null)}
        }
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
        if(requestCode==786){val reply=authResult;authResult=null;reply?.success(resultCode==Activity.RESULT_OK);return}
        if(requestCode==784||requestCode==785){
            val reply=transferResult?:return
            val pass=transferPassword;val raw=transferRaw
            transferResult=null;transferPassword="";transferRaw=""
            val uri=data?.data
            if(resultCode!=Activity.RESULT_OK||uri==null){reply.success(null);return}
            vaultWork(reply){
                if(requestCode==784){
                    val bytes=TransferFile.seal(raw,pass)
                    val output=contentResolver.openOutputStream(uri,"wt")?:throw IllegalStateException("File unavailable")
                    output.use{it.write(bytes)}
                    "saved"
                }else{
                    val input=contentResolver.openInputStream(uri)?:throw IllegalStateException("File unavailable")
                    val bytes=input.use{
                        val out=java.io.ByteArrayOutputStream();val buf=ByteArray(16384)
                        while(true){val count=it.read(buf);if(count<0)break;require(out.size()+count<=2*1024*1024+52);out.write(buf,0,count)}
                        out.toByteArray()
                    }
                    TransferFile.open(bytes,pass)
                }
            }
            return
        }
        if(requestCode==783){
            val reply=vaultResult?:return
            val title=vaultTitle;vaultResult=null;vaultTitle=""
            val uri=data?.data
            if(resultCode!=Activity.RESULT_OK||uri==null){reply.success(null);return}
            vaultWork(reply){DocumentVault.import(this,uri,title)}
            return
        }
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
