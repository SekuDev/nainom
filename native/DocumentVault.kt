package com.nainom.app

import android.content.Context
import android.graphics.Bitmap
import android.graphics.BitmapFactory
import android.graphics.Color
import android.graphics.pdf.PdfRenderer
import android.net.Uri
import android.os.ParcelFileDescriptor
import android.security.keystore.KeyGenParameterSpec
import android.security.keystore.KeyProperties
import android.util.AtomicFile
import org.json.JSONObject
import java.io.ByteArrayOutputStream
import java.io.File
import java.security.KeyStore
import java.util.UUID
import javax.crypto.Cipher
import javax.crypto.KeyGenerator
import javax.crypto.SecretKey
import javax.crypto.spec.GCMParameterSpec

/** Local sample-document store. Each file and metadata record has its own random GCM IV. */
object DocumentVault {
    private const val alias="nainom_document_v1"
    private const val maxBytes=5*1024*1024
    private fun root(c:Context)=File(c.filesDir,"sample_documents").apply{mkdirs()}
    private fun file(c:Context,id:String,suffix:String):File {
        require(Regex("[0-9a-fA-F-]{36}").matches(id))
        return File(root(c),id+suffix)
    }
    private fun key(create:Boolean):SecretKey{
        val store=KeyStore.getInstance("AndroidKeyStore").apply{load(null)}
        val existing=store.getKey(alias,null)
        if(existing is SecretKey)return existing
        require(create)
        val generator=KeyGenerator.getInstance(KeyProperties.KEY_ALGORITHM_AES,"AndroidKeyStore")
        generator.init(KeyGenParameterSpec.Builder(alias,KeyProperties.PURPOSE_ENCRYPT or KeyProperties.PURPOSE_DECRYPT)
            .setBlockModes(KeyProperties.BLOCK_MODE_GCM)
            .setEncryptionPaddings(KeyProperties.ENCRYPTION_PADDING_NONE)
            .setKeySize(256).setRandomizedEncryptionRequired(true).build())
        return generator.generateKey()
    }
    private fun encrypt(bytes:ByteArray,context:String):ByteArray{
        val cipher=Cipher.getInstance("AES/GCM/NoPadding")
        cipher.init(Cipher.ENCRYPT_MODE,key(true))
        require(cipher.iv.size==12)
        cipher.updateAAD(context.toByteArray(Charsets.UTF_8))
        return cipher.iv+cipher.doFinal(bytes)
    }
    private fun decrypt(bytes:ByteArray,context:String):ByteArray{
        require(bytes.size>=28&&bytes.size<=maxBytes+4096)
        val cipher=Cipher.getInstance("AES/GCM/NoPadding")
        cipher.init(Cipher.DECRYPT_MODE,key(false),GCMParameterSpec(128,bytes.copyOfRange(0,12)))
        cipher.updateAAD(context.toByteArray(Charsets.UTF_8))
        return cipher.doFinal(bytes,12,bytes.size-12)
    }
    private fun atomic(file:File,data:ByteArray){
        val a=AtomicFile(file)
        val stream=a.startWrite()
        try{stream.write(data);a.finishWrite(stream)}catch(e:Exception){a.failWrite(stream);throw e}
    }
    private fun read(file:File,context:String):ByteArray=decrypt(AtomicFile(file).readFully(),context)
    private fun meta(c:Context,id:String):JSONObject=JSONObject(String(read(file(c,id,".meta"),"$id.meta"),Charsets.UTF_8))
    @Synchronized fun list(c:Context):List<Map<String,Any>>{
        return root(c).listFiles().orEmpty().filter{it.name.endsWith(".meta")}.map{
            val id=it.name.removeSuffix(".meta")
            val m=meta(c,id)
            mapOf("id" to id,"title" to m.getString("title"),"mime" to m.getString("mime"),"size" to m.getInt("size"),"created" to m.getLong("created"))
        }.sortedByDescending{it["created"] as Long}
    }
    @Synchronized fun import(c:Context,uri:Uri,title:String):String{
        require(title.isNotBlank()&&title.length<=80)
        require(list(c).size<20)
        val mime=c.contentResolver.getType(uri)?:throw IllegalArgumentException("Unknown file type")
        require(mime in listOf("image/jpeg","image/png","application/pdf"))
        val data=c.contentResolver.openInputStream(uri)?.use{input->
            val out=ByteArrayOutputStream()
            val buffer=ByteArray(16384)
            while(true){
                val n=input.read(buffer);if(n<0)break
                require(out.size()+n<=maxBytes)
                out.write(buffer,0,n)
            }
            out.toByteArray()
        }?:throw IllegalArgumentException("File unavailable")
        require(data.isNotEmpty())
        if(mime=="application/pdf")require(data.size>=5&&String(data.copyOfRange(0,5),Charsets.US_ASCII)=="%PDF-")
        else{
            val options=BitmapFactory.Options().apply{inJustDecodeBounds=true}
            BitmapFactory.decodeByteArray(data,0,data.size,options)
            require(options.outWidth in 1..16000&&options.outHeight in 1..16000)
        }
        val id=UUID.randomUUID().toString()
        val info=JSONObject().put("title",title).put("mime",mime).put("size",data.size).put("created",System.currentTimeMillis())
        val payload=file(c,id,".bin")
        try{
            atomic(payload,encrypt(data,"$id.bin"))
            atomic(file(c,id,".meta"),encrypt(info.toString().toByteArray(Charsets.UTF_8),"$id.meta"))
        }catch(e:Exception){AtomicFile(payload).delete();throw e}
        return id
    }
    @Synchronized fun remove(c:Context,id:String){
        meta(c,id)
        AtomicFile(file(c,id,".bin")).delete()
        AtomicFile(file(c,id,".meta")).delete()
    }
    @Synchronized fun cleanTemporary(c:Context){
        File(c.cacheDir,"vault_preview").listFiles().orEmpty().forEach{it.delete()}
    }
    @Synchronized fun preview(c:Context,id:String,page:Int):Map<String,Any>{
        val info=meta(c,id)
        val bytes=read(file(c,id,".bin"),"$id.bin")
        var count=1
        var rendered:Bitmap?=null
        if(info.getString("mime")=="application/pdf"){
            val dir=File(c.cacheDir,"vault_preview").apply{mkdirs()}
            val tmp=File.createTempFile("view_",".pdf",dir)
            try{
                tmp.writeBytes(bytes)
                ParcelFileDescriptor.open(tmp,ParcelFileDescriptor.MODE_READ_ONLY).use{fd->
                    PdfRenderer(fd).use{renderer->
                        count=renderer.pageCount
                        require(page in 0 until count)
                        renderer.openPage(page).use{p->
                            val scale=minOf(2.0,1200.0/maxOf(p.width,p.height))
                            val pageBitmap=Bitmap.createBitmap(maxOf(1,(p.width*scale).toInt()),maxOf(1,(p.height*scale).toInt()),Bitmap.Config.ARGB_8888)
                            pageBitmap.eraseColor(Color.WHITE)
                            try{p.render(pageBitmap,null,null,PdfRenderer.Page.RENDER_MODE_FOR_DISPLAY);rendered=pageBitmap}catch(e:Exception){pageBitmap.recycle();throw e}
                        }
                    }
                }
            }finally{tmp.delete()}
        }else{
            require(page==0)
            val bounds=BitmapFactory.Options().apply{inJustDecodeBounds=true}
            BitmapFactory.decodeByteArray(bytes,0,bytes.size,bounds)
            require(bounds.outWidth>0&&bounds.outHeight>0)
            var sample=1
            while(maxOf(bounds.outWidth,bounds.outHeight)/sample>1600)sample*=2
            rendered=BitmapFactory.decodeByteArray(bytes,0,bytes.size,BitmapFactory.Options().apply{inSampleSize=sample})?:throw IllegalArgumentException("Unreadable image")
        }
        val bitmap=rendered?:throw IllegalArgumentException("Preview unavailable")
        try{
            val out=ByteArrayOutputStream()
            require(bitmap.compress(Bitmap.CompressFormat.PNG,100,out))
            return mapOf("image" to out.toByteArray(),"pages" to count)
        }finally{bitmap.recycle()}
    }
}
