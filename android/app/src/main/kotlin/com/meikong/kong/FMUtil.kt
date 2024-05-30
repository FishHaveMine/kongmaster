package com.meikong.kong

import java.math.BigInteger
import java.nio.ByteBuffer
import java.security.MessageDigest
import java.security.NoSuchAlgorithmException
import java.security.NoSuchProviderException
import java.util.*
import kotlin.experimental.and


object FMUtil {
    /**
     * byte 数组拼凑才一起 例 new byte[]{a,b} new byte[]{c} return new byte[]{a,b,c}
     *
     * @param arrays
     * @return
     */
    fun concat(vararg arrays: ByteArray): ByteArray {
        var length = 0
        for (array in arrays) {
            length += array.size
        }
        val result = ByteArray(length)
        var pos = 0
        for (array in arrays) {
            System.arraycopy(array, 0, result, pos, array.size)
            pos += array.size
        }
        return result
    }

    fun intToBytes(num: Int, length: Int): ByteArray? {
        return intToBytes(num, length, true)
    }

    /**
     * int 转byte数组
     *
     * @param number    int 值
     * @param length    byte的数组长度
     * @param bigEndian 大小端 true 大端高位在前 false 小端地位在前
     * @return
     */
    fun intToBytes(number: Int, length: Int, bigEndian: Boolean): ByteArray? {
        return if (length < 1) {
            null
        } else {
            var temp = number
            val b = ByteArray(length)
            var i: Int
            if (bigEndian) {
                i = b.size - 1
                while (i > -1) {
                    b[i] = Integer.valueOf(temp and 0Xff).toByte()
                    temp = temp shr 8
                    --i
                }
            } else {
                i = 0
                while (i < b.size) {
                    b[i] = Integer.valueOf(temp and 0xff).toByte()
                    temp = temp shr 8
                    ++i
                }
            }
            b
        }
    }

    /**
     * byte 数组转换成int
     *
     * @param bytes 字节数组
     * @return 一个整型数据
     */
    fun byteToInt(bytes: ByteArray): Long {
        var num: Long = 0
        var temp: Long
        for (i in bytes.indices) {
            temp = (0xff and bytes[i].toInt() shl (bytes.size - 1 - i) * 8).toLong()
            num = num or temp
        }
        return num
    }

    fun longToBytes(num: Long, length: Int): ByteArray {
        return longToBytes(num, true, length)
    }

    /**
     * 长整形转换成网络传输的字节流（字节数组）型数据
     * 默认大端
     *
     * @param num 一个长整型数据
     * @return 4个字节的自己数组
     */
    @JvmOverloads
    fun longToBytes(num: Long, big: Boolean = true, length: Int = 8): ByteArray {
        val bytes = ByteArray(length)
        for (i in 0 until length) {
            if (big) {
                bytes[length - 1 - i] = (0xff and (num shr i * 8).toInt()).toByte()
            } else {
                bytes[i] = (0xff and (num shr i * 8).toInt()).toByte()
            }
        }
        return bytes
    }

    /**
     * 大数字转换字节流（字节数组）型数据
     *
     * @param n
     * @return
     */
    fun byteConvert32Bytes(n: BigInteger?): ByteArray? {
        var tmpd = null as ByteArray?
        if (n == null) {
            return null
        }
        if (n.toByteArray().size == 33) {
            tmpd = ByteArray(32)
            System.arraycopy(n.toByteArray(), 1, tmpd, 0, 32)
        } else if (n.toByteArray().size == 32) {
            tmpd = n.toByteArray()
        } else {
            tmpd = ByteArray(32)
            for (i in 0 until 32 - n.toByteArray().size) {
                tmpd[i] = 0
            }
            System.arraycopy(
                n.toByteArray(),
                0,
                tmpd,
                32 - n.toByteArray().size,
                n.toByteArray().size
            )
        }
        return tmpd
    }

    /**
     * 换字节流（字节数组）型数据转大数字
     *
     * @param b
     * @return
     */
    fun byteConvertInteger(b: ByteArray): BigInteger {
        if (b[0] < 0) {
            val temp = ByteArray(b.size + 1)
            temp[0] = 0
            System.arraycopy(b, 0, temp, 1, b.size)
            return BigInteger(temp)
        }
        return BigInteger(b)
    }

    /**
     * 根据字节数组获得值(十六进制数字)
     *
     * @param bytes
     * @return
     */
    fun getHexString(bytes: ByteArray): String {
        return getHexString(bytes, true)
    }

    /**
     * 根据字节数组获得值(十六进制数字)
     *
     * @param bytes
     * @param upperCase
     * @return
     */
    fun getHexString(bytes: ByteArray, upperCase: Boolean): String {
        var ret = ""
        for (i in bytes.indices) {
            ret += Integer.toString((bytes[i] and 0xff.toByte()) + 0x100, 16).substring(1)
        }
        return if (upperCase) ret.uppercase(Locale.getDefault()) else ret
    }

    /**
     * 打印十六进制字符串
     *
     * @param bytes
     */
    fun printHexString(bytes: ByteArray) {
        for (i in bytes.indices) {
            var hex = Integer.toHexString((bytes[i] and 0xFF.toByte()).toInt())
            if (hex.length == 1) {
                hex = "0$hex"
            }
            print("0x" + hex.uppercase(Locale.getDefault()) + ",")
        }
        println("")
    }


    /**
     * Convert char to byte
     *
     * @param c char
     * @return byte
     */
    fun charToByte(c: Char): Byte {
        return "0123456789ABCDEF".indexOf(c).toByte()
    }

    /**
     * 用于建立十六进制字符的输出的小写字符数组
     */
    private val DIGITS_LOWER = charArrayOf(
        '0', '1', '2', '3', '4', '5',
        '6', '7', '8', '9', 'a', 'b', 'c', 'd', 'e', 'f'
    )

    /**
     * 用于建立十六进制字符的输出的大写字符数组
     */
    private val DIGITS_UPPER = charArrayOf(
        '0', '1', '2', '3', '4', '5',
        '6', '7', '8', '9', 'A', 'B', 'C', 'D', 'E', 'F'
    )
    /**
     * 将字节数组转换为十六进制字符数组
     *
     * @param data        byte[]
     * @param toLowerCase `true` 传换成小写格式 ， `false` 传换成大写格式
     * @return 十六进制char[]
     */
    /**
     * 将字节数组转换为十六进制字符数组
     *
     * @param data byte[]
     * @return 十六进制char[]
     */
    @JvmOverloads
    fun encodeHex(data: ByteArray, toLowerCase: Boolean = true): CharArray {
        return encodeHex(data, if (toLowerCase) DIGITS_LOWER else DIGITS_UPPER)
    }

    /**
     * 将字节数组转换为十六进制字符数组
     *
     * @param data     byte[]
     * @param toDigits 用于控制输出的char[]
     * @return 十六进制char[]
     */
    internal fun encodeHex(data: ByteArray, toDigits: CharArray): CharArray {
        val l = data.size
        val out = CharArray(l shl 1)
        // two characters form the hex value.
        var i = 0
        var j = 0
        while (i < l) {
            out[j++] = toDigits[0xF0 and data[i].toInt() ushr 4]
            out[j++] = toDigits[0x0F and data[i].toInt()]
            i++
        }
        return out
    }
    /**
     * 将字节数组转换为十六进制字符串
     *
     * @param data        byte[]
     * @param toLowerCase `true` 传换成小写格式 ， `false` 传换成大写格式
     * @return 十六进制String
     */
    /**
     * 将字节数组转换为十六进制字符串
     *
     * @param data byte[]
     * @return 十六进制String
     */
    @JvmOverloads
    fun encodeHexString(data: ByteArray, toLowerCase: Boolean = true): String {
        return encodeHexString(data, if (toLowerCase) DIGITS_LOWER else DIGITS_UPPER)
    }

    /**
     * 将字节数组转换为十六进制字符串
     *
     * @param data     byte[]
     * @param toDigits 用于控制输出的char[]
     * @return 十六进制String
     */
    internal fun encodeHexString(data: ByteArray, toDigits: CharArray): String {
        return String(encodeHex(data, toDigits))
    }

    /**
     * 将十六进制字符数组转换为字节数组
     *
     * @param data 十六进制char[]
     * @return byte[]
     * @throws RuntimeException 如果源十六进制字符数组是一个奇怪的长度，将抛出运行时异常
     */
    fun decodeHex(data: CharArray): ByteArray {
        val len = data.size
        if (len and 0x01 != 0) {
            throw RuntimeException("Odd number of characters.")
        }
        val out = ByteArray(len shr 1)

        // two characters form the hex value.
        var i = 0
        var j = 0
        while (j < len) {
            var f = toDigit(data[j], j) shl 4
            j++
            f = f or toDigit(data[j], j)
            j++
            out[i] = (f and 0xFF).toByte()
            i++
        }
        return out
    }

    /**
     * 将十六进制字符转换成一个整数
     *
     * @param ch    十六进制char
     * @param index 十六进制字符在字符数组中的位置
     * @return 一个整数
     * @throws RuntimeException 当ch不是一个合法的十六进制字符时，抛出运行时异常
     */
    internal fun toDigit(ch: Char, index: Int): Int {
        val digit = ch.digitToIntOrNull(16) ?: -1
        if (digit == -1) {
            throw RuntimeException(
                "Illegal hexadecimal character " + ch
                        + " at index " + index
            )
        }
        return digit
    }

    /**
     * 数字字符串转ASCII码字符串
     *
     * @param content 字符串
     * @return ASCII字符串
     */
    fun StringToAsciiString(content: String): String {
        var result = ""
        val max = content.length
        for (i in 0 until max) {
            val c = content[i]
            val b = Integer.toHexString(c.code)
            result = result + b
        }
        return result
    }

    /**
     * 十六进制转字符串
     *
     * @param hexString  十六进制字符串
     * @param encodeType 编码类型4：Unicode，2：普通编码
     * @return 字符串
     */
    fun hexStringToString(hexString: String, encodeType: Int): String {
        var result = ""
        val max = hexString.length / encodeType
        for (i in 0 until max) {
            val c = hexStringToAlgorism(
                hexString
                    .substring(i * encodeType, (i + 1) * encodeType)
            ).toChar()
            result += c
        }
        return result
    }

    /**
     * 十六进制字符串装十进制
     *
     * @param hex 十六进制字符串
     * @return 十进制数值
     */
    fun hexStringToAlgorism(hex: String): Int {
        var hex = hex
        hex = hex.uppercase(Locale.getDefault())
        val max = hex.length
        var result = 0
        for (i in max downTo 1) {
            val c = hex[i - 1]
            var algorism = 0
            algorism = if (c >= '0' && c <= '9') {
                c - '0'
            } else {
                c.code - 55
            }
            result += (Math.pow(16.0, (max - i).toDouble()) * algorism).toInt()
        }
        return result
    }

    /**
     * @param bString
     * @return 将二进制转换为十六进制字符输出
     */
    fun binaryString2hexString(bString: String?): String {
        if (bString == null || bString == "" || bString.length % 8 != 0) {
        }
        val tmp = StringBuffer()
        var iTmp = 0
        var i = 0
        while (i < bString!!.length) {
            iTmp = 0
            for (j in 0..3) {
                iTmp += bString.substring(i + j, i + j + 1).toInt() shl 4 - j - 1
            }
            tmp.append(Integer.toHexString(iTmp))
            i += 4
        }
        return tmp.toString()
    }

    /**
     * 十六转二进制
     *
     * @param hex 十六进制字符串
     * @return 二进制字符串
     */
    fun hexStringToBinary(hex: String): String {
        var hex = hex
        hex = hex.uppercase(Locale.getDefault())
        var result = ""
        val max = hex.length
        for (i in 0 until max) {
            val c = hex[i]
            when (c) {
                '0' -> result += "0000"
                '1' -> result += "0001"
                '2' -> result += "0010"
                '3' -> result += "0011"
                '4' -> result += "0100"
                '5' -> result += "0101"
                '6' -> result += "0110"
                '7' -> result += "0111"
                '8' -> result += "1000"
                '9' -> result += "1001"
                'A' -> result += "1010"
                'B' -> result += "1011"
                'C' -> result += "1100"
                'D' -> result += "1101"
                'E' -> result += "1110"
                'F' -> result += "1111"
            }
        }
        return result
    }

    /**
     * ASCII码字符串转数字字符串
     *
     * @param content ASCII字符串
     * @return 字符串
     */
    fun AsciiStringToString(content: String): String {
        var result = ""
        val length = content.length / 2
        for (i in 0 until length) {
            val c = content.substring(i * 2, i * 2 + 2)
            val a = hexStringToAlgorism(c)
            val b = a.toChar()
            val d = b.toString()
            result += d
        }
        return result
    }

    /**
     * 将十进制转换为指定长度的十六进制字符串
     *
     * @param algorism  int 十进制数字
     * @param maxLength int 转换后的十六进制字符串长度
     * @return String 转换后的十六进制字符串
     */
    fun algorismToHexString(algorism: Int, maxLength: Int): String {
        var result = ""
        result = Integer.toHexString(algorism)
        if (result.length % 2 == 1) {
            result = "0$result"
        }
        return patchHexString(result.uppercase(Locale.getDefault()), maxLength)
    }

    /**
     * 字节数组转为普通字符串（ASCII对应的字符）
     *
     * @param bytearray byte[]
     * @return String
     */
    fun byteToString(bytearray: ByteArray): String {
        var result = ""
        var temp: Char
        val length = bytearray.size
        for (i in 0 until length) {
            temp = Char(bytearray[i].toUShort())
            result += temp
        }
        return result
    }

    /**
     * 二进制字符串转十进制
     *
     * @param binary 二进制字符串
     * @return 十进制数值
     */
    fun binaryToAlgorism(binary: String): Int {
        val max = binary.length
        var result = 0
        for (i in max downTo 1) {
            val c = binary[i - 1]
            val algorism = c - '0'
            result += (Math.pow(2.0, (max - i).toDouble()) * algorism).toInt()
        }
        return result
    }

    /**
     * 十进制转换为十六进制字符串
     *
     * @param algorism int 十进制的数字
     * @return String 对应的十六进制字符串
     */
    fun algorismToHEXString(algorism: Int): String {
        var result = ""
        result = Integer.toHexString(algorism)
        if (result.length % 2 == 1) {
            result = "0$result"
        }
        result = result.uppercase(Locale.getDefault())
        return result
    }

    /**
     * HEX字符串前补0，主要用于长度位数不足。
     *
     * @param str       String 需要补充长度的十六进制字符串
     * @param maxLength int 补充后十六进制字符串的长度
     * @return 补充结果
     */
    fun patchHexString(str: String, maxLength: Int): String {
        var str = str
        var temp = ""
        for (i in 0 until maxLength - str.length) {
            temp = "0$temp"
        }
        str = (temp + str).substring(0, maxLength)
        return str
    }

    /**
     * 将一个字符串转换为int
     *
     * @param s          String 要转换的字符串
     * @param defaultInt int 如果出现异常,默认返回的数字
     * @param radix      int 要转换的字符串是什么进制的,如16 8 10.
     * @return int 转换后的数字
     */
    fun parseToInt(s: String, defaultInt: Int, radix: Int): Int {
        var i = 0
        i = try {
            s.toInt(radix)
        } catch (ex: NumberFormatException) {
            defaultInt
        }
        return i
    }

    /**
     * 将一个十进制形式的数字字符串转换为int
     *
     * @param s          String 要转换的字符串
     * @param defaultInt int 如果出现异常,默认返回的数字
     * @return int 转换后的数字
     */
    fun parseToInt(s: String, defaultInt: Int): Int {
        var i = 0
        i = try {
            s.toInt()
        } catch (ex: NumberFormatException) {
            defaultInt
        }
        return i
    }

    /**
     * 十六进制串转化为byte数组
     *
     * @return the array of byte
     */
    @Throws(IllegalArgumentException::class)
    fun hexToByte(hex: String): ByteArray {
        require(hex.length % 2 == 0)
        val arr = hex.toCharArray()
        val b = ByteArray(hex.length / 2)
        var i = 0
        var j = 0
        val l = hex.length
        while (i < l) {
            val swap = "" + arr[i++] + arr[i]
            val byteint = swap.toInt(16) and 0xFF
            b[j] = byteint.toByte()
            i++
            j++
        }
        return b
    }

    private val buffer: ByteBuffer = ByteBuffer.allocate(8)
    fun bytesToLong(b: ByteArray?):Long {

        if (b != null) {
            buffer.put(b, 0, b.size)
        };

        buffer.flip();//need flip

        return buffer.getLong();

    }



    fun byteToLong(bytes: ByteArray): Long {
        var value: Long = 0
        for (b in bytes) {
            value = (value shl 8) + (b and 0xFF.toByte())
        }
        return value
    }

    /**
     * 截取数组
     *
     * @param input
     * @param startIndex 起始 位置
     * @param length     数组长度
     * @return
     */
    fun subByteArray(input: ByteArray?, startIndex: Int, length: Int): ByteArray {
        val bt = ByteArray(length)
        System.arraycopy(input, startIndex, bt, 0, bt.size)
        return bt
    }

    fun copyOfRange(original: ByteArray?, from: Int, to: Int): ByteArray {
        return if (original == null) {
            throw NullPointerException(" original Arrays is null")
        } else if (to - from <= 0) {
            throw IllegalArgumentException(" from[$from]>to[$to]")
        } else if (original.size >= to && original.size >= from) {
            val newLength = to - from
            val result = ByteArray(newLength)
            for (i in 0 until newLength) {
                result[i] = original[from + i]
            }
            result
        } else {
            throw IllegalArgumentException(" ")
        }
    }

    /**
     * Sm3 hash
     *
     * @param var1
     * @return
     */
    fun Sm3digest(var1: ByteArray?): ByteArray? {
        return try {
            val var3 = MessageDigest.getInstance("SM3", "DoubleCA-JCE")
            var3.update(var1)
            var3.digest()
        } catch (var4: NoSuchAlgorithmException) {
            null
        } catch (var5: NoSuchProviderException) {
            null
        }
    }


    /**
     * byte数组转十六进制字符串
     *
     * @param bytes     数组
     * @param separator 分隔符
     * @return
     */
    fun bytesToHexString(bytes: ByteArray?, separator: String): String {
        var s = "0"
        val hexString = StringBuilder()
        if (bytes != null && bytes.size > 0) {
            for (b in bytes) {
                val n: Byte = b and 0xff.toByte()
                if (n < 0x10) {
                    hexString.append("0")
                }
                hexString.append(Integer.toHexString(n.toInt()))
                if ("0" != separator) {
                    hexString.append(separator)
                }
            }
            s = hexString.substring(0, hexString.length - 1)
        }
        return s.uppercase(Locale.getDefault())
    }

    /**
     * id数组反转
     *
     * @param tagId
     * @return
     */
    fun getTagId(tagId: ByteArray): String {
        if (tagId.size == 8) {
            val newId = ByteArray(tagId.size)
            for (i in tagId.indices) {
                newId[i] = tagId[tagId.size - 1 - i]
            }
            return bytesToHexString(newId, ":").uppercase(Locale.getDefault())
        }
        return bytesToHexString(tagId, ":").uppercase(Locale.getDefault())
    }


    /**
     * 数组反转
     *
     * @param src
     * @return
     */
    fun reverseByte(src: ByteArray): ByteArray {
        val des = ByteArray(src.size)
        for (i in src.indices) {
            des[i] = src[src.size - 1 - i]
        }
        return des
    }

    fun hexStrAdd(hex: String): String {
        var hex = hex
        val count = 4 - hex.length
        for (i in 0 until count) {
            hex = "0$hex"
        }
        return hex
    }
}