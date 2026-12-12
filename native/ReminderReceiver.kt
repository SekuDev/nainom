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
import java.util.TimeZone
import java.util.Locale

object ReminderStore {
    private fun prefs(c:Context)=c.getSharedPreferences("nainom_reminders",Context.MODE_PRIVATE)
    fun enabled(c:Context,family:Boolean=false)=prefs(c).getBoolean(if(family)"family_enabled" else "enabled",false)
    fun exactAvailable(c:Context)=Build.VERSION.SDK_INT<31 || alarms(c).canScheduleExactAlarms()
    private fun alarms(c:Context)=c.getSystemService(Context.ALARM_SERVICE) as AlarmManager
    private fun data(c:Context,family:Boolean=false)=JSONArray(prefs(c).getString(if(family)"family_schedules" else "schedules","[]") ?: "[]")
    private fun pending(c:Context,id:String,day:Int,flag:Int):PendingIntent? {
        val i=Intent(c,ReminderReceiver::class.java).setAction("com.nainom.app.REMINDER").setData(Uri.Builder().scheme("nainom").authority("reminder").appendPath(id).appendPath(day.toString()).build())
        return PendingIntent.getBroadcast(c,0,i,flag or PendingIntent.FLAG_IMMUTABLE)
    }
    private fun forEntries(a:JSONArray, block:(JSONObject,Int)->Unit) {
        for(i in 0 until a.length()){
            val m=a.getJSONObject(i)
            val ds=m.getJSONArray("weekdays")
            if(m.optInt("intervalDays",0)>0)block(m,0)
            else for(j in 0 until ds.length())block(m,ds.getInt(j))
        }
    }
    private fun cancel(c:Context,a:JSONArray){
        forEntries(a){m,d->pending(c,m.getString("id"),d,PendingIntent.FLAG_NO_CREATE)?.let{alarms(c).cancel(it);it.cancel()}}
    }
    private fun ordinal(c:Calendar):Long{
        val utc=Calendar.getInstance(TimeZone.getTimeZone("UTC")).apply {
            clear();set(c.get(Calendar.YEAR),c.get(Calendar.MONTH),c.get(Calendar.DAY_OF_MONTH),0,0,0)
        }
        return utc.timeInMillis/86400000L
    }
    private fun matches(m:JSONObject,day:Int,c:Calendar):Boolean{
        val interval=m.optInt("intervalDays",0)
        if(interval==0)return (c.get(Calendar.DAY_OF_WEEK)+5)%7+1==day
        if(interval !in 2..30||day!=0)return false
        val fmt=SimpleDateFormat("yyyy-MM-dd",Locale.US).apply{isLenient=false}
        val parsed=fmt.parse(m.optString("startDate",""))?:return false
        val anchor=Calendar.getInstance().apply{time=parsed}
        val days=ordinal(c)-ordinal(anchor)
        return days>=0&&days%interval==0L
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
        for(i in 0..maxOf(7,m.optInt("intervalDays",0))){
            val date=fmt.format(cal.time)
            if(end.isNotEmpty()&&date>end)return null
            if(matches(m,day,cal)&&cal.timeInMillis>now&&(start.isEmpty()||date>=start))return cal.timeInMillis
            cal.add(Calendar.DAY_OF_YEAR,1)
        }
        return null
    }
    private fun schedule(c:Context,m:JSONObject,day:Int){
        val time=next(m,day,System.currentTimeMillis())?:return
        val pi=pending(c,m.getString("id"),day,PendingIntent.FLAG_UPDATE_CURRENT)?:return
        if(exactAvailable(c)) {
            try { alarms(c).setExactAndAllowWhileIdle(AlarmManager.RTC_WAKEUP,time,pi);return } catch(_:SecurityException){}
        }
        alarms(c).setAndAllowWhileIdle(AlarmManager.RTC_WAKEUP,time,pi)
    }
    fun configure(c:Context,raw:String,on:Boolean,family:Boolean=false):Boolean{
        val next=JSONArray(raw)
        require(next.length()<=100)
        for(i in 0 until next.length())require(next.getJSONObject(i).getString("id").startsWith("family:")==family)
        val ids=HashSet<String>()
        for(i in 0 until next.length()){
            val item=next.getJSONObject(i)
            val interval=item.optInt("intervalDays",0)
            require(interval==0||interval in 2..30)
            require(ids.add(item.getString("id")))
            if(interval>0){
                val anchor=item.getString("startDate")
                require(Regex("[0-9]{4}-[0-9]{2}-[0-9]{2}").matches(anchor))
                require(SimpleDateFormat("yyyy-MM-dd",Locale.US).apply{isLenient=false}.parse(anchor)!=null)
            }else require(item.getJSONArray("weekdays").length()>0)
        }
        forEntries(next){m,d->require((d in 1..7||d==0&&m.optInt("intervalDays",0)>0) && m.getInt("hour") in 0..23 && m.getInt("minute") in 0..59 && m.getString("id").isNotBlank())}
        val previous=data(c,family)
        val wasEnabled=enabled(c,family)
        val key=if(family)"family_schedules" else "schedules"
        val flag=if(family)"family_enabled" else "enabled"
        if(!prefs(c).edit().putString(key,raw).putBoolean(flag,on).commit())return false
        try {
            cancel(c,previous)
            if(on)forEntries(next){m,d->schedule(c,m,d)}
        } catch(e:Exception) {
            try { cancel(c,next) } catch(_:Exception) {}
            prefs(c).edit().putString(key,previous.toString()).putBoolean(flag,wasEnabled).commit()
            if(wasEnabled)try { forEntries(previous){m,d->schedule(c,m,d)} } catch(_:Exception) {}
            throw e
        }
        return true
    }
    fun rebuild(c:Context){for(family in listOf(false,true)){if(enabled(c,family)){val a=data(c,family);cancel(c,a);forEntries(a){m,d->schedule(c,m,d)}}}}
    fun fire(c:Context,id:String,day:Int){
        val family=id.startsWith("family:")
        if(!enabled(c,family))return
        forEntries(data(c,family)){m,d->
            if(m.getString("id")==id&&d==day){
                schedule(c,m,d)
                val fmt=SimpleDateFormat("yyyy-MM-dd",Locale.US)
                val today=fmt.format(Calendar.getInstance().time)
                val end=m.optString("endDate","")
                val start=m.optString("startDate","")
                if((end.isNotEmpty()&&today>end)||(start.isNotEmpty()&&today<start))return@forEntries
                val now=Calendar.getInstance()
                if(!matches(m,day,now))return@forEntries
                val manager=c.getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
                val ch="nainom_test"
                if(Build.VERSION.SDK_INT>=26)manager.createNotificationChannel(NotificationChannel(ch,"Nainom test notifications",NotificationManager.IMPORTANCE_DEFAULT))
                val launch=c.packageManager.getLaunchIntentForPackage(c.packageName)
                val open=launch?.let{PendingIntent.getActivity(c,1,it,PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE)}
                val b=if(Build.VERSION.SDK_INT>=26)Notification.Builder(c,ch)else Notification.Builder(c)
                b.setSmallIcon(android.R.drawable.ic_dialog_info).setContentTitle(if(family)"Nainom family reminder" else "Nainom reminder").setVisibility(Notification.VISIBILITY_PRIVATE).setContentText(if(family)"Open Family profiles to review the schedule. Do not take an extra dose." else "Review your schedule. This is not an instruction to take another dose.").setAutoCancel(true)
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
                Intent.ACTION_BOOT_COMPLETED,Intent.ACTION_TIME_CHANGED,Intent.ACTION_TIMEZONE_CHANGED,Intent.ACTION_MY_PACKAGE_REPLACED,"android.app.action.SCHEDULE_EXACT_ALARM_PERMISSION_STATE_CHANGED"->ReminderStore.rebuild(c)
            }
        }catch(_:Exception){ /* Experimental delivery can fail. */ }
    }
}
