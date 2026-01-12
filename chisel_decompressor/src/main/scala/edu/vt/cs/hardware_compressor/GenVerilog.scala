package edu.vt.cs.hardware_compressor

import chisel3._
import edu.vt.cs.hardware_compressor._
import java.io.PrintWriter
import java.nio.file.Paths
import scala.util.Using

/**
 * Verilog generation utility for LZ compression hardware.
 *
 * Usage examples:
 *   sbt "runMain edu.vt.cs.hardware_compressor.GenVerilog --compression LZ --config configFiles/lz.csv --gen-decompressor"
 *   sbt "runMain edu.vt.cs.hardware_compressor.GenVerilog --compression LZ --config configFiles/lz.csv --gen-decompressor --print-config"
 */
object GenVerilog extends App {
  private object options {
    var compression: Option[String] = None
    var hdlType: Option[String] = None
    var genCompressor: Boolean = false
    var genDecompressor: Boolean = false
    var genCppConfig: Option[String] = None
    var cppConfigPrefix: String = ""
    var configFile: Option[String] = None
    var chiselArgs: Iterable[String] = Seq.empty
    var printConfig: Boolean = false
  }

  private var argsList: List[String] = args.toList
  while(argsList.nonEmpty) {
    argsList match {
    case "--compression" :: compression :: rem =>
      options.compression = Some(compression)
      argsList = rem
    case "--config" :: config :: rem =>
      options.configFile = Some(config)
      argsList = rem
    case "--gen-compressor" :: rem =>
      options.genCompressor = true
      argsList = rem
    case "--gen-decompressor" :: rem =>
      options.genDecompressor = true
      argsList = rem
    case "--gen-cpp-config" :: file :: rem =>
      options.genCppConfig = Some(file)
      argsList = rem
    case "--cpp-config-prefix" :: prefix :: rem =>
      options.cppConfigPrefix = prefix
      argsList = rem
    case "--print-config" :: rem =>
      options.printConfig = true
      argsList = rem
    case "--no-print-config" :: rem =>
      options.printConfig = false
      argsList = rem
    case "--" :: rem =>
      options.chiselArgs = options.chiselArgs ++ rem
      argsList = Nil
    case rem =>
      options.chiselArgs = options.chiselArgs ++ rem
      argsList = Nil
    }
  }

  if(options.compression.isDefined) {
    val stage = new chisel3.stage.ChiselStage()
    def emitter(gen: => RawModule, args: Iterable[String]) =
      stage.emitVerilog(gen, args.toArray)
    val configPath = Paths.get(options.configFile.get)
    options.compression.get match {
    case "LZ" =>
      val params = lz.Parameters.fromCSV(configPath)
      if(options.printConfig) params.print()
      options.genCppConfig.foreach(f => Using(new PrintWriter(f))(w =>
        params.genCppDefines(w, options.cppConfigPrefix)))
      if(options.genCompressor) {
        System.err.println("Warning: LZ Compressor is not available in this build")
        // emitter(new lz.LZCompressor(params), options.chiselArgs)
      }
      if(options.genDecompressor)
        emitter(new lz.LZDecompressor(params), options.chiselArgs)
    case a => throw new IllegalArgumentException(s"Unknown compression type: $a (only 'LZ' is supported)")
    }
  } else {
    System.err.println("Usage: GenVerilog --compression LZ --config <path> [--gen-decompressor] [--print-config]")
    System.err.println("")
    System.err.println("Options:")
    System.err.println("  --compression LZ          Compression type (only LZ supported)")
    System.err.println("  --config <path>           Path to CSV configuration file")
    System.err.println("  --gen-decompressor        Generate decompressor Verilog")
    System.err.println("  --gen-compressor          Generate compressor Verilog (not implemented)")
    System.err.println("  --print-config            Print configuration parameters")
    System.err.println("  --gen-cpp-config <path>   Generate C++ header with defines")
    System.err.println("  --cpp-config-prefix <p>   Prefix for C++ defines")
  }

  private def argSplit(args: String): Array[String] = {
    var splitArgs = collection.mutable.ArrayBuffer.empty[String]
    var curArg = new collection.mutable.StringBuilder()
    var nonEmpty = false
    var quote: Option[Char] = None
    var i = 0
    while(i < args.length) {
      args(i) match {
      case '\\' =>
        i += 1
        if(args.length <= i)
          throw new IllegalArgumentException("invalid escape sequence")
        curArg += args(i)
      case '\"' | '\'' if quote.isEmpty =>
        quote = Some(args(i))
        nonEmpty = true
      case c if quote.exists(c == _) =>
        quote = None
      case c if c.isWhitespace && quote.isEmpty =>
        if(curArg.nonEmpty || nonEmpty) {
          splitArgs += curArg.result()
          curArg.clear()
          nonEmpty = false
        }
      case c =>
        curArg += c
      }

      i += 1
    }

    if(quote.nonEmpty)
      throw new IllegalArgumentException("unclosed quote")

    splitArgs.toArray
  }
}
