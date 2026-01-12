package edu.vt.cs.hardware_compressor.util

import scala.language.implicitConversions

/**
 * Implicit class providing bit-width operations on integers.
 * These operations are commonly used for sizing hardware components.
 */
object WidthOps {

  /**
   * Extension methods for Int providing hardware sizing utilities.
   */
  implicit class IntWidthOps(val n: Int) extends AnyVal {

    /**
     * Number of bits needed to index into an array of this size.
     * For n items, we need ceil(log2(n)) bits to represent indices 0 to n-1.
     * Special case: n <= 1 returns 1 (minimum 1 bit for any index).
     */
    def idxBits: Int = {
      if (n <= 1) 1
      else {
        var bits = 0
        var value = n - 1
        while (value > 0) {
          bits += 1
          value >>= 1
        }
        bits
      }
    }

    /**
     * Number of bits needed to represent values from 0 to n (inclusive).
     * This is ceil(log2(n+1)).
     */
    def valBits: Int = {
      if (n <= 0) 1
      else {
        var bits = 0
        var value = n
        while (value > 0) {
          bits += 1
          value >>= 1
        }
        bits
      }
    }

    /**
     * The "space" of a bit width - how many values can be represented.
     * For n bits, this is 2^n.
     */
    def space: BigInt = BigInt(1) << n

    /**
     * Maximum value representable with this many bits.
     * For n bits, this is 2^n - 1.
     */
    def maxVal: BigInt = (BigInt(1) << n) - 1

    /**
     * Ceiling power of 2 - smallest power of 2 >= n.
     */
    def ceilPow2: BigInt = {
      if (n <= 0) BigInt(1)
      else if (isPow2) BigInt(n)
      else BigInt(1) << idxBits
    }

    /**
     * Check if n is a power of 2.
     */
    def isPow2: Boolean = n > 0 && (n & (n - 1)) == 0
  }

  /**
   * Extension methods for BigInt providing hardware sizing utilities.
   */
  implicit class BigIntWidthOps(val n: BigInt) extends AnyVal {

    def idxBits: Int = {
      if (n <= 1) 1
      else n.toInt.idxBits
    }

    def valBits: Int = {
      if (n <= 0) 1
      else n.toInt.valBits
    }

    def intValue: Int = n.toInt

    def isPow2: Boolean = n > 0 && (n & (n - 1)) == 0
  }
}
