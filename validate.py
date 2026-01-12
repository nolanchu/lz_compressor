#!/usr/bin/env python3
"""
LZ Compressor End-to-End Validation Script

Generates test data or uses provided data file, runs VCS simulation,
and validates compressed output using the Python reference decoder.

Usage:
    # Test with generated patterns:
    python validate.py [--num-pages N] [--page-size S] [--verbose]

    # Test with specific data file:
    python validate.py --data-file dacapo_avrora_rand1k [--num-pages N]
"""

import os
import sys
import subprocess
import argparse
import random
import struct
import re
from pathlib import Path
from typing import List, Tuple, Optional
from dataclasses import dataclass


def get_params_from_sv(sv_dir: str = "."):
    """Read CAM_SIZE from lz_pkg.sv and return matching LZParameters."""
    pkg_path = os.path.join(sv_dir, "lz_pkg.sv")
    cam_size = 1016  # default

    if os.path.exists(pkg_path):
        with open(pkg_path, "r") as f:
            content = f.read()
        match = re.search(r'parameter\s+int\s+CAM_SIZE\s*=\s*(\d+)', content)
        if match:
            cam_size = int(match.group(1))

    return cam_size


# Import the reference decoder
# Adjust path if needed
sys.path.insert(0, str(Path(__file__).parent))
try:
    from lz_codec import LZParameters, decode_with_trace
except ImportError:
    # Inline minimal decoder if import fails
    print("Warning: Could not import lz_codec, using inline decoder")
    
    @dataclass
    class LZParameters:
        character_bits: int = 8
        cam_size: int = 1016
        escape_character: int = 103
        min_chars_to_encode: int = 4
        max_chars_to_encode: int = 4095
        
        def __post_init__(self):
            self.cam_size_idx_bits = (self.cam_size - 1).bit_length()
            self.min_encoding_chars = ((self.character_bits + 1 + self.cam_size_idx_bits) // self.character_bits) + 1
            self.min_encoding_bits = self.min_encoding_chars * self.character_bits
            self.min_encoding_length_bits = self.min_encoding_bits - self.character_bits - 1 - self.cam_size_idx_bits
            self.max_length_field_value = (1 << self.min_encoding_length_bits) - 1
            self.extra_char_length_increase = (1 << self.character_bits) - 1
    
    def decode_with_trace(data: bytes, params: LZParameters = None):
        """Minimal reference decoder."""
        params = params or LZParameters()
        history = []
        result = bytearray()
        trace = []
        pos = 0
        
        def add_to_history(b):
            history.append(b)
            if len(history) > params.cam_size:
                history.pop(0)
        
        while pos < len(data):
            if data[pos] == params.escape_character:
                if pos + 1 >= len(data):
                    break
                second = data[pos + 1]
                escape_msb = (params.escape_character >> 7) & 1
                second_msb = (second >> 7) & 1
                
                if escape_msb != second_msb:
                    # Encoding
                    header_int = 0
                    for i in range(params.min_encoding_chars):
                        if pos + i < len(data):
                            header_int = (header_int << 8) | data[pos + i]
                    
                    length_field = header_int & params.max_length_field_value
                    cam_address = (header_int >> params.min_encoding_length_bits) & ((1 << params.cam_size_idx_bits) - 1)
                    match_length = params.min_chars_to_encode + length_field
                    needs_cont = (length_field == params.max_length_field_value)
                    
                    pos += params.min_encoding_chars
                    
                    if needs_cont:
                        while pos < len(data):
                            byte_val = data[pos]
                            pos += 1
                            if byte_val == 255:
                                match_length += 255
                            else:
                                match_length += byte_val
                                break
                    
                    # Copy from history
                    copied = []
                    history_len = len(history)
                    for i in range(match_length):
                        read_pos = cam_address + i
                        if read_pos < history_len:
                            b = history[read_pos]
                        else:
                            overlap_idx = read_pos - history_len
                            b = copied[overlap_idx]
                        copied.append(b)
                    
                    result.extend(copied)
                    for b in copied:
                        add_to_history(b)
                else:
                    # Escaped literal
                    result.append(params.escape_character)
                    add_to_history(params.escape_character)
                    pos += 2
            else:
                result.append(data[pos])
                add_to_history(data[pos])
                pos += 1
        
        return bytes(result), trace


class TestDataGenerator:
    """Generate various test data patterns."""
    
    @staticmethod
    def zeros(size: int) -> bytes:
        """All zeros - should compress very well."""
        return bytes(size)
    
    @staticmethod
    def ones(size: int) -> bytes:
        """All 0xFF - should compress very well."""
        return bytes([0xFF] * size)
    
    @staticmethod
    def sequential(size: int) -> bytes:
        """Sequential bytes 0,1,2,...,255,0,1,... - no compression."""
        return bytes([i % 256 for i in range(size)])
    
    @staticmethod
    def random_bytes(size: int, seed: int = None) -> bytes:
        """Random bytes - minimal compression."""
        if seed is not None:
            random.seed(seed)
        return bytes([random.randint(0, 255) for _ in range(size)])
    
    @staticmethod
    def repeated_pattern(size: int, pattern: bytes) -> bytes:
        """Repeat a pattern - compression depends on pattern length."""
        result = bytearray()
        while len(result) < size:
            result.extend(pattern)
        return bytes(result[:size])
    
    @staticmethod
    def text_like(size: int, seed: int = None) -> bytes:
        """Text-like data with common English patterns."""
        if seed is not None:
            random.seed(seed)
        
        words = [
            b"the ", b"and ", b"that ", b"have ", b"for ",
            b"not ", b"with ", b"you ", b"this ", b"but ",
            b"from ", b"they ", b"were ", b"been ", b"have ",
            b"hello ", b"world ", b"test ", b"data ", b"page ",
        ]
        
        result = bytearray()
        while len(result) < size:
            result.extend(random.choice(words))
        return bytes(result[:size])
    
    @staticmethod
    def escape_heavy(size: int) -> bytes:
        """Data with many escape characters (0x67)."""
        # Mix of escape chars and other data
        result = bytearray()
        for i in range(size):
            if i % 3 == 0:
                result.append(0x67)  # Escape char
            else:
                result.append(i % 256)
        return bytes(result[:size])
    
    @staticmethod
    def sparse(size: int, density: float = 0.1, seed: int = None) -> bytes:
        """Sparse data - mostly zeros with some random bytes."""
        if seed is not None:
            random.seed(seed)
        result = bytearray(size)
        num_nonzero = int(size * density)
        for _ in range(num_nonzero):
            pos = random.randint(0, size - 1)
            result[pos] = random.randint(1, 255)
        return bytes(result)


def run_vcs_simulation(input_file: str, output_file: str,
                       sv_dir: str, verbose: bool = False) -> Tuple[bool, int]:
    """
    Run VCS simulation with given input/output files.

    Returns (success, cycle_count).
    """
    # Check if simv exists
    simv_path = os.path.join(sv_dir, "simv")
    if not os.path.exists(simv_path):
        print(f"simv not found, attempting to compile...")
        compile_cmd = [
            "vcs", "-full64", "-sverilog", "-timescale=1ns/1ps",
            "-f", "filelist.f", "lz_file_tb.sv",
            "-top", "lz_file_tb", "-o", "simv", "-q"
        ]
        try:
            result = subprocess.run(compile_cmd, cwd=sv_dir, capture_output=True, text=True)
            if result.returncode != 0:
                print(f"Compilation failed: {result.stderr}")
                return False, 0
            print("Compilation successful")
        except Exception as e:
            print(f"Compilation error: {e}")
            return False, 0

    # Run simulation
    cmd = [
        simv_path,
        "-no_save",
        f"+INPUT_FILE={input_file}",
        f"+OUTPUT_FILE={output_file}",
    ]

    if verbose:
        print(f"Running: {' '.join(cmd)}")

    try:
        result = subprocess.run(
            cmd,
            cwd=sv_dir,
            capture_output=True,
            text=True,
            timeout=300  # 5 minute timeout
        )

        if verbose:
            print(result.stdout)

        if result.returncode != 0:
            print(f"Simulation failed with return code {result.returncode}")
            if verbose:
                print(result.stderr)
            return False, 0

        # Check for errors in output
        if "ERROR" in result.stdout:
            print(f"Simulation reported errors")
            if verbose:
                print(result.stdout)
            return False, 0

        # Parse cycle count from output (format: "Cycles: %0d")
        cycle_count = 0
        match = re.search(r'Cycles:\s*(\d+)', result.stdout)
        if match:
            cycle_count = int(match.group(1))

        return True, cycle_count

    except subprocess.TimeoutExpired:
        print("Simulation timed out")
        return False, 0
    except Exception as e:
        print(f"Simulation error: {e}")
        return False, 0


def validate_compression(original: bytes, compressed: bytes, 
                         params: LZParameters = None,
                         verbose: bool = False) -> Tuple[bool, str]:
    """
    Validate that compressed data decompresses to original.
    
    Returns (success, message).
    """
    params = params or LZParameters()
    
    try:
        decompressed, trace = decode_with_trace(compressed, params)
    except Exception as e:
        return False, f"Decoder error: {e}"
    
    if decompressed != original:
        # Find first mismatch
        for i in range(min(len(original), len(decompressed))):
            if original[i] != decompressed[i]:
                return False, (
                    f"Mismatch at byte {i}: "
                    f"original=0x{original[i]:02X}, decompressed=0x{decompressed[i]:02X}"
                )
        
        if len(original) != len(decompressed):
            return False, (
                f"Length mismatch: original={len(original)}, "
                f"decompressed={len(decompressed)}"
            )
        
        return False, "Unknown mismatch"
    
    ratio = len(compressed) / len(original) if len(original) > 0 else 0
    return True, f"OK (ratio={ratio:.3f})"


def run_test(name: str, data: bytes, sv_dir: str, work_dir: str,
             params: LZParameters = None, verbose: bool = False) -> Tuple[bool, str, float, int]:
    """
    Run a single compression test.

    Returns (success, message, compression_ratio, cycle_count).
    """
    input_file = os.path.join(work_dir, "input.bin")
    output_file = os.path.join(work_dir, "output.bin")

    # Write input
    with open(input_file, "wb") as f:
        f.write(data)

    # Run simulation
    sim_success, cycles = run_vcs_simulation(input_file, output_file, sv_dir, verbose)
    if not sim_success:
        return False, "Simulation failed", 0.0, 0

    # Read compressed output
    if not os.path.exists(output_file):
        return False, "No output file", 0.0, 0

    with open(output_file, "rb") as f:
        compressed = f.read()

    if len(compressed) == 0:
        return False, "Empty output", 0.0, 0

    # Validate with params from SV config
    success, msg = validate_compression(data, compressed, params=params, verbose=verbose)
    ratio = len(compressed) / len(data) if len(data) > 0 else 0

    return success, msg, ratio, cycles


def main():
    parser = argparse.ArgumentParser(description="LZ Compressor Validation")
    parser.add_argument("--sv-dir", default=".", help="Directory with SV files")
    parser.add_argument("--work-dir", default="/tmp/lz_validate", help="Working directory")
    parser.add_argument("--page-size", type=int, default=4096, help="Page size in bytes")
    parser.add_argument("--num-pages", type=int, default=10, help="Number of pages to test")
    parser.add_argument("--verbose", "-v", action="store_true", help="Verbose output")
    parser.add_argument("--quick", action="store_true", help="Quick test with small data")
    parser.add_argument("--data-file", type=str, help="Use data from file instead of generated patterns")
    args = parser.parse_args()
    
    # Create work directory
    os.makedirs(args.work_dir, exist_ok=True)

    # Get params from SV config
    cam_size = get_params_from_sv(args.sv_dir)
    params = LZParameters(cam_size=cam_size)
    print(f"Using CAM_SIZE={cam_size} (from lz_pkg.sv)")

    # Define test cases
    gen = TestDataGenerator()

    if args.data_file:
        # Load data from file and create test cases from pages
        if not os.path.exists(args.data_file):
            print(f"Error: Data file '{args.data_file}' not found")
            return 1

        with open(args.data_file, "rb") as f:
            file_data = f.read()

        page_size = args.page_size
        max_pages = len(file_data) // page_size
        num_pages = min(args.num_pages, max_pages)

        print(f"Loading {num_pages} pages from {args.data_file}")
        print(f"File size: {len(file_data):,} bytes ({len(file_data)/1024:.1f} KB)")

        test_cases = []
        for i in range(num_pages):
            page_data = file_data[i * page_size:(i + 1) * page_size]
            test_cases.append((f"page_{i}", page_data))

    elif args.quick:
        # Quick test with small data
        test_cases = [
            ("zeros_64", gen.zeros(64)),
            ("sequential_64", gen.sequential(64)),
            ("pattern_ABCD", gen.repeated_pattern(64, b"ABCD")),
            ("text_64", gen.text_like(64, seed=42)),
        ]
    else:
        # Full test suite
        page_size = args.page_size
        test_cases = [
            # Basic patterns
            ("zeros", gen.zeros(page_size)),
            ("ones", gen.ones(page_size)),
            ("sequential", gen.sequential(page_size)),
            
            # Random data
            ("random_seed0", gen.random_bytes(page_size, seed=0)),
            ("random_seed1", gen.random_bytes(page_size, seed=1)),
            
            # Patterns
            ("pattern_ABCD", gen.repeated_pattern(page_size, b"ABCD")),
            ("pattern_short", gen.repeated_pattern(page_size, b"AB")),
            ("pattern_long", gen.repeated_pattern(page_size, b"ABCDEFGHIJKLMNOP")),
            
            # Text-like
            ("text_seed0", gen.text_like(page_size, seed=0)),
            ("text_seed1", gen.text_like(page_size, seed=1)),
            
            # Edge cases
            ("escape_heavy", gen.escape_heavy(page_size)),
            ("sparse_10pct", gen.sparse(page_size, 0.1, seed=42)),
            ("sparse_50pct", gen.sparse(page_size, 0.5, seed=42)),
        ]
        
        # Add random pages
        for i in range(args.num_pages):
            test_cases.append((f"random_page_{i}", gen.random_bytes(page_size, seed=100+i)))
    
    # Run tests
    print(f"Running {len(test_cases)} tests...")
    print(f"Page size: {args.page_size} bytes")
    print(f"SV directory: {args.sv_dir}")
    print("-" * 60)

    passed = 0
    failed = 0
    results = []
    total_input_bytes = 0
    total_output_bytes = 0
    total_cycles = 0

    for name, data in test_cases:
        print(f"Testing {name} ({len(data)} bytes)... ", end="", flush=True)

        success, msg, ratio, cycles = run_test(name, data, args.sv_dir, args.work_dir, params, args.verbose)

        if success:
            print(f"PASS (ratio={ratio:.3f}, cycles={cycles})")
            passed += 1
            total_input_bytes += len(data)
            total_output_bytes += int(len(data) * ratio)
            total_cycles += cycles
        else:
            print(f"FAIL: {msg}")
            failed += 1

        results.append((name, success, msg, ratio, cycles, len(data)))

    # Summary
    print("-" * 60)
    print(f"Results: {passed}/{len(test_cases)} passed")

    if passed > 0:
        print("")
        print("=== Throughput Statistics ===")
        print(f"Total input:     {total_input_bytes:,} bytes")
        print(f"Total output:    {total_output_bytes:,} bytes")
        print(f"Total cycles:    {total_cycles:,}")
        if total_cycles > 0:
            throughput = total_input_bytes / total_cycles
            print(f"Avg throughput:  {throughput:.3f} bytes/cycle")
            print(f"Avg cycles/byte: {total_cycles / total_input_bytes:.2f}")
        avg_ratio = total_output_bytes / total_input_bytes if total_input_bytes > 0 else 0
        print(f"Avg ratio:       {avg_ratio:.3f}")

    if failed > 0:
        print("\nFailed tests:")
        for name, success, msg, ratio, cycles, size in results:
            if not success:
                print(f"  {name}: {msg}")
        return 1

    return 0


if __name__ == "__main__":
    sys.exit(main())
