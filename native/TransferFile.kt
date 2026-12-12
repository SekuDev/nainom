package com.nainom.app

import java.security.SecureRandom
import javax.crypto.Cipher
import javax.crypto.SecretKeyFactory
import javax.crypto.spec.GCMParameterSpec
import javax.crypto.spec.PBEKeySpec
import javax.crypto.spec.SecretKeySpec

/** Versioned, portable sample-schedule envelope. Not a device-key backup. */
object TransferFile {
    private val magic="NAINOM01".toByteArray(Charsets.US_ASCII)
    private const val maxBytes=2*1024*1024
    private const val rounds=600000
    private fun key(password:String,salt:ByteArray):SecretKeySpec{
        require(password.length in 12..128)
        val chars=password.toCharArray()
        val spec=PBEKeySpec(chars,salt,rounds,256)
        try{
            val raw=SecretKeyFactory.getInstance("PBKDF2WithHmacSHA256").generateSecret(spec).encoded
            try{return SecretKeySpec(raw,"AES")}finally{raw.fill(0)}
        }finally{spec.clearPassword();chars.fill('\u0000')}
    }
    fun seal(raw:String,password:String):ByteArray{
        val plain=raw.toByteArray(Charsets.UTF_8)
        require(plain.size in 1..maxBytes)
        val salt=ByteArray(16);val nonce=ByteArray(12)
        SecureRandom().apply{nextBytes(salt);nextBytes(nonce)}
        val head=magic+salt+nonce
        val c=Cipher.getInstance("AES/GCM/NoPadding")
        c.init(Cipher.ENCRYPT_MODE,key(password,salt),GCMParameterSpec(128,nonce))
        c.updateAAD(head)
        try{return head+c.doFinal(plain)}finally{plain.fill(0)}
    }
    fun open(file:ByteArray,password:String):String{
        require(file.size in 53..maxBytes+52)
        require(file.copyOfRange(0,8).contentEquals(magic))
        val salt=file.copyOfRange(8,24);val nonce=file.copyOfRange(24,36)
        val c=Cipher.getInstance("AES/GCM/NoPadding")
        c.init(Cipher.DECRYPT_MODE,key(password,salt),GCMParameterSpec(128,nonce))
        c.updateAAD(file.copyOfRange(0,36))
        val plain=c.doFinal(file,36,file.size-36)
        try{return String(plain,Charsets.UTF_8)}finally{plain.fill(0)}
    }
}
