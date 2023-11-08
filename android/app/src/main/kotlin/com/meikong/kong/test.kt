package com.meikong.kong

import java.nio.ByteBuffer
import java.util.*
import kotlin.experimental.xor

class test {
    var _sbox = arrayOf(
        byteArrayOf(0, 1, 3, 6, 7, 4, 5, 2),
        byteArrayOf(0, 1, 7, 4, 3, 6, 5, 2),
        byteArrayOf(0, 3, 1, 6, 7, 5, 4, 2),
        byteArrayOf(0, 7, 3, 5, 1, 4, 6, 2)
    )
    var rev_sbox = arrayOf(
        byteArrayOf(0, 1, 7, 2, 5, 6, 3, 4),
        byteArrayOf(0, 1, 7, 4, 3, 6, 5, 2),
        byteArrayOf(0, 2, 7, 1, 6, 5, 3, 4),
        byteArrayOf(0, 4, 7, 2, 5, 3, 6, 1)
    )

    fun longToByteArray(value: Long): ByteArray {
        val bytes = ByteArray(8)
        ByteBuffer.wrap(bytes).putLong(value)
        return bytes
    }


    fun num2bits(num: Long, bitlength: Int): ByteArray {
        var num = num
        val bits = ByteArray(bitlength)
        for (i in 0 until bitlength) {
            bits[i] = (num and 0x01).toByte()
            num = num shr 1
        }
        return bits
    }

    fun bits2num(bits: ByteArray): Long {
        var num: Long = 0
        for (i in bits.indices) {
            num += bits[i].toLong() shl i
            //System.out.println(num);
        }
        return num
    }

    fun _update_round_counter(counter: LinkedList<Int>): LinkedList<Int> {
        val t = 1 xor counter[counter.size - 1] xor counter[counter.size - 2]
        //System.out.println(t);
        counter.removeLast()
        counter.addFirst(t)
        return counter
    }

    fun _update_rev_round_counter(rev_counter: LinkedList<Int>): LinkedList<Int> {
        val t = 1 xor rev_counter[0] xor rev_counter[rev_counter.size - 1]
        //System.out.println(t);
        rev_counter.removeFirst()
        rev_counter.addLast(t)
        return rev_counter
    }

    fun encrypt(plaintext: Long, long_key: Long, short_key: Long): Long {
        val block_bits = 48
        var counter = LinkedList<Int>()
        counter.add(0, 0)
        counter.add(1, 0)
        counter.add(2, 0)
        counter.add(3, 0)
        counter.add(4, 0)
        counter.add(5, 0)
        //byte counter[] = {0, 0, 0, 0, 0, 0};
        val text = num2bits(plaintext, block_bits)
        val round_key = num2bits(long_key, block_bits)
        val perm_key = num2bits(short_key, block_bits * 2 / 3)
        val state = ByteArray(block_bits)
        for (j in 0 until block_bits) {
            //key xor
            for (i in 0 until block_bits) {
                text[i] = text[i] xor round_key[i]
            }

            // linear diffusion
            for (i in 0 until block_bits - 1) {
                state[3 * i % (block_bits - 1)] = text[i]
                state[block_bits - 1] = text[block_bits - 1]
            }

            // round counter
            counter = _update_round_counter(counter)
            for (i in counter.indices) {
                state[i] = state[i] xor counter[i].toByte()
            }

            //keyed sbox
            for (i in 0 until block_bits / 3) {
                val t1 = ByteArray(3)
                val t2 = ByteArray(2)
                for (k in 0..2) {
                    t1[k] = state[3 * i + k]
                }
                for (k in 0..1) {
                    t2[k] = perm_key[2 * i + k]
                }
                val before = bits2num(t1).toInt()
                val after = num2bits(_sbox[bits2num(t2).toInt()][before].toLong(), 3)
                for (n in 0..2) {
                    text[3 * i + n] = after[n]
                }
            }
        }
        val back_value = bits2num(text)
        return back_value
    }

    fun decrypt(plaintext: Long, long_key: Long, short_key: Long): Long {
        val block_bits = 48
        val state = ByteArray(block_bits)
        val text = num2bits(plaintext, block_bits)
        val round_key = num2bits(long_key, block_bits)
        val perm_key = num2bits(short_key, block_bits * 2 / 3)
        var rev_counter = LinkedList<Int>()
        rev_counter.add(0, 1)
        rev_counter.add(1, 0)
        rev_counter.add(2, 0)
        rev_counter.add(3, 1)
        rev_counter.add(4, 0)
        rev_counter.add(5, 0)
        for (j in 0 until block_bits) {
            for (i in 0 until block_bits / 3) {
                val t1 = ByteArray(3)
                val t2 = ByteArray(2)
                for (k in 0..2) {
                    t1[k] = text[3 * i + k]
                }
                for (k in 0..1) {
                    t2[k] = perm_key[2 * i + k]
                }
                //                sys(t1);
                val before = bits2num(t1).toInt()
                //                System.out.println(i+"----"+before);
                val after = num2bits(rev_sbox[bits2num(t2).toInt()][before].toLong(), 3)
                //                sys(after);
                for (n in 0..2) {
                    state[3 * i + n] = after[n]
                }
            }
            rev_counter = _update_rev_round_counter(rev_counter)
            for (i in rev_counter.indices) {
                state[i] = state[i] xor rev_counter[i].toByte()
            }
            for (i in 0 until block_bits) {
                var n = 0
                if (i < 16) {
                    n = i * 3
                } else if (i > 15 && i < 32) {
                    n = (i - 16) * 3 + 1
                } else if (i >= 32) {
                    n = (i - 32) * 3 + 2
                }
                text[i] = state[n]
            }
            for (i in 0 until block_bits) {
                text[i] = text[i] xor round_key[i]
            }
        }
        var a = ""
        for (i in text.indices) {
            a += text[i]
        }
        val b = "ssssss"
        println(b)
        println(a)
        return bits2num(text)
    }

    fun sys(value: ByteArray) {
        var a = ""
        for (i in value.indices) {
            a += '_'+value[i].toInt()
        }
        println(a)
    }
}