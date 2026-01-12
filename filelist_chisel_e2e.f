// Filelist for LZ E2E test with Chisel decompressor
// Usage: vcs -f filelist_chisel_e2e.f -top lz_e2e_chisel_tb

// Package (must be first)
lz_pkg.sv

// SV Compressor components
lz_history.sv
lz_fifo.sv
lz_encoder.sv
lz_match_tracker.sv
lz_compressor.sv

// Adapter and wrapper for Chisel decompressor
lz_decomp_adapter.sv
lz_decompressor_wrapper.sv
lz_decomp_output_collector.sv

// Chisel-generated decompressor (must be generated first!)
LZDecompressor.v

// Testbench
lz_e2e_chisel_tb.sv
