package edu.vt.cs.hardware_compressor.util

import chisel3._
import chisel3.util._

/**
 * A bundle representing one side of a streaming interface.
 * Uses a variable-width valid/ready handshake with parallel data.
 *
 * @param width Maximum number of elements that can be transferred per cycle
 * @param gen The Chisel type of each element
 */
class StreamIO[T <: Data](width: Int, gen: T) extends Bundle {
  /** Number of valid elements (0 to width) */
  val valid = Output(UInt(log2Ceil(width + 1).W))

  /** Number of elements the receiver can accept (0 to width) */
  val ready = Input(UInt(log2Ceil(width + 1).W))

  /** Vector of data elements */
  val bits = Output(Vec(width, gen))

  /** Indicates this is the final data in the stream */
  val finished = Output(Bool())
}

/**
 * Flipped version of StreamIO (for input ports).
 */
class StreamIOFlipped[T <: Data](width: Int, gen: T) extends Bundle {
  /** Number of valid elements (0 to width) */
  val valid = Input(UInt(log2Ceil(width + 1).W))

  /** Number of elements we can accept (0 to width) */
  val ready = Output(UInt(log2Ceil(width + 1).W))

  /** Vector of data elements */
  val bits = Input(Vec(width, gen))

  /** Indicates this is the final data in the stream */
  val finished = Input(Bool())
}

/**
 * A bundle containing both input and output streaming interfaces.
 * This is the main interface bundle for compression/decompression modules.
 *
 * @param inWidth Number of input elements per cycle
 * @param inGen Type of input elements
 * @param outWidth Number of output elements per cycle
 * @param outGen Type of output elements
 */
class StreamBundle[TIn <: Data, TOut <: Data](
    inWidth: Int,
    inGen: TIn,
    outWidth: Int,
    outGen: TOut
) extends Bundle {
  /** Input stream (data flows in) */
  val in = new StreamIOFlipped(inWidth, inGen)

  /** Output stream (data flows out) */
  val out = new StreamIO(outWidth, outGen)
}

object StreamBundle {
  def apply[TIn <: Data, TOut <: Data](
      inWidth: Int,
      inGen: TIn,
      outWidth: Int,
      outGen: TOut
  ): StreamBundle[TIn, TOut] = new StreamBundle(inWidth, inGen, outWidth, outGen)
}
