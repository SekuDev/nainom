package com.nainom.app

import android.app.AlarmManager
import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.net.Uri
import android.os.Build
import org.json.JSONArray
import org.json.JSONObject
import java.text.SimpleDateFormat
import java.util.Calendar
import java.util.Locale

object ReminderStore {
    private fun prefs(c:Context)=c.getSharedPreferences("nainom_reminders",Context.MODE_PRIVATE)
    fun enabled(c:Context)=prefs(c).getBoolean("enabled",false)
    private fun alarms(c:Context)=c.getSystemService(Context.ALARM_SERVICE) as AlarmManager
    private fun data(c:Context)=JSONArray(prefs(c).getString("schedules","[]") ?: "[]")
    private fun pending(c:Context,id:String,day:Int,flag:Int):PendingIntent? {
        val i=Intent(c,ReminderReceiver::class.java).setAction("com.nainom.app.REMINDER").setData(Uri.Builder().scheme("nainom").authority("reminder").appendPath(id).appendPath(day.toString()).build())
        return PendingIntent.getBroadcast(c,0,i,flag or PendingIntent.FLAG_IMMUTABLE)
    }
    private fun forEntries(a:JSONArray, block:(JSONObject,Int)->Unit) {
        for(i in 0 until a.length()){
            val m=a.getJSONObject(i)
            val ds=m.getJSONArray("weekdays")
            for(j in 0 until ds.length())block(m,ds.getInt(j))
        }
    }
    private fun cancel(c:Context,a:JSONArray){
        forEntries(a){m,d->pending(c,m.getString("id"),d,PendingIntent.FLAG_NO_CREATE)?.let{alarms(c).cancel(it);it.cancel()}}
    }
    private fun next(m:JSONObject,day:Int,now:Long):Long?{
        val fmt=SimpleDateFormat("yyyy-MM-dd",Locale.US)
        val start=m.optString("startDate","")
        val end=m.optString("endDate","")
        val cal=Calendar.getInstance().apply{timeInMillis=now;set(Calendar.HOUR_OF_DAY,m.getInt("hour"));set(Calendar.MINUTE,m.getInt("minute"));set(Calendar.SECOND,0);set(Calendar.MILLISECOND,0)}
        if(start.isNotEmpty()&&fmt.format(cal.time)<start){
            val dt=fmt.parse(start)?:return null
            cal.time=dt;cal.set(Calendar.HOUR_OF_DAY,m.getInt("hour"));cal.set(Calendar.MINUTE,m.getInt("minute"))
        }
        for(i in 0..7){
            val date=fmt.format(cal.time)
            if(end.isNotEmpty()&&date>end)return null
            val iso=(cal.get(Calendar.DAY_OF_WEEK)+5)%7+1
            if(iso==day&&cal.timeInMillis>now&&(start.isEmpty()||date>=start))return cal.timeInMillis
            cal.add(Calendar.DAY_OF_YEAR,1)
        }
        return null
    }
    private fun schedule(c:Context,m:JSONObject,day:Int){
        val time=next(m,day,System.currentTimeMillis())?:return
        val pi=pending(c,m.getString("id"),day,PendingIntent.FLAG_UPDATE_CURRENT)?:return
        if(Build.VERSION.SDK_INT>=23)alarms(c).setAndAllowWhileIdle(AlarmManager.RTC_WAKEUP,time,pi)
        else alarms(c).set(AlarmManager.RTC_WAKEUP,time,pi)
    }
    fun configure(c:Context,raw:String,on:Boolean):Boolean{
        val next=JSONArray(raw)
        require(next.length()<=100)
        forEntries(next){m,d->require(d in 1..7 && m.getInt("hour") in 0..23 && m.getInt("minute") in 0..59 && m.getString("id").isNotBlank())}
        cancel(c,data(c))
        if(!prefs(c).edit().putString("schedules",raw).putBoolean("enabled",on).commit())return false
        if(on)forEntries(next){m,d->schedule(c,m,d)}
        return true
    }
    fun rebuild(c:Context){if(enabled(c)){val a=data(c);cancel(c,a);forEntries(a){m,d->schedule(c,m,d)}}}
    fun fire(c:Context,id:String,day:Int){
        if(!enabled(c))return
        forEntries(data(c)){m,d->
            if(m.getString("id")==id&&d==day){
                schedule(c,m,d)
                val fmt=SimpleDateFormat("yyyy-MM-dd",Locale.US)
                val today=fmt.format(Calendar.getInstance().time)
                val end=m.optString("endDate","")
                if(end.isNotEmpty()&&today>end)return@forEntries
                val manager=c.getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
                val ch="nainom_test"
                if(Build.VERSION.SDK_INT>=26)manager.createNotificationChannel(NotificationChannel(ch,"Nainom test notifications",NotificationManager.IMPORTANCE_DEFAULT))
                val launch=c.packageManager.getLaunchIntentForPackage(c.packageName)
                val open=launch?.let{PendingIntent.getActivity(c,1,it,PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE)}
                val b=if(Build.VERSION.SDK_INT>=26)Notification.Builder(c,ch)else Notification.Builder(c)
                b.setSmallIcon(android.R.drawable.ic_dialog_info).setContentTitle("Nainom • Experimental reminder").setContentText("Review your schedule. This is not an instruction to take another dose.").setAutoCancel(true)
                if(open!=null)b.setContentIntent(open)
                try{manager.notify(id.hashCode()*31+day,b.build())}catch(_:SecurityException){}
            }
        }
    }
}
class ReminderReceiver:BroadcastReceiver(){
    override fun onReceive(c:Context,i:Intent){
        try{
            when(i.action){
                "com.nainom.app.REMINDER"->{val p=i.data?.pathSegments?:return;if(p.size==2)ReminderStore.fire(c,p[0],p[1].toInt())}
                Intent.ACTION_BOOT_COMPLETED,Intent.ACTION_TIME_CHANGED,Intent.ACTION_TIMEZONE_CHANGED,Intent.ACTION_MY_PACKAGE_REPLACED->ReminderStore.rebuild(c)
            }
        }catch(_:Exception){ /* Experimental delivery can fail. */ }
    }
}
