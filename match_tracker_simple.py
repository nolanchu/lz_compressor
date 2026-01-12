#!/usr/bin/env python3
"""
SIMPLIFIED Match Tracker with Lazy Matching - FIXED VERSION

Key insight: The "pending" buffer is at most MIN_MATCH-1 = 3 bytes for failed searches.
We treat pending as an extension of history - making history effectively "undoable".

CRITICAL FIX: Use proper circular buffer indexing to avoid index shift issues.
"""

import os
import re
from typing import List, Tuple, Set, Optional


def get_cam_size_from_sv(sv_dir: str = ".") -> int:
    """Read CAM_SIZE from lz_pkg.sv."""
    pkg_path = os.path.join(sv_dir, "lz_pkg.sv")
    if os.path.exists(pkg_path):
        with open(pkg_path, "r") as f:
            content = f.read()
        match = re.search(r'parameter\s+int\s+CAM_SIZE\s*=\s*(\d+)', content)
        if match:
            return int(match.group(1))
    return 1016  # default


# Read CAM_SIZE from lz_pkg.sv at module load time
_CAM_SIZE = get_cam_size_from_sv(os.path.dirname(os.path.abspath(__file__)))


class MatchTrackerSimple:
    HIST_SIZE = _CAM_SIZE  # Read from lz_pkg.sv
    MIN_MATCH = 4
    MAX_MATCH = 4095

    def __init__(self, debug=False):
        self.debug = debug
        self.reset()

    def reset(self):
        # History buffer (circular)
        self.history = [0] * self.HIST_SIZE
        self.hist_count = 0     # How many bytes written total
        self.hist_wr_ptr = 0    # Next write position

        # Pending buffer: bytes being examined, NOT yet committed
        self.pending = []

        # Current search state
        self.searching = False
        self.active_candidates: Set[int] = set()
        self.search_offset = 0

        # Snapshot of history state at search start
        self.hist_count_at_start = 0
        self.hist_wr_ptr_at_start = 0

        # Match result
        self.match_addr = 0
        self.match_count = 0

    def log(self, msg):
        if self.debug:
            print(f"  {msg}")

    def log_state(self):
        if self.debug:
            print(f"  [hist={self.hist_count}, pending={len(self.pending)}, "
                  f"searching={self.searching}, offset={self.search_offset}]")

    def hist_full(self) -> bool:
        return self.hist_count >= self.HIST_SIZE

    def current_hist_len(self) -> int:
        """Current logical history length (capped at HIST_SIZE)."""
        return min(self.hist_count, self.HIST_SIZE)

    def write_history(self, byte_val: int):
        """Write a byte to history (circular buffer)."""
        self.history[self.hist_wr_ptr] = byte_val
        self.hist_wr_ptr = (self.hist_wr_ptr + 1) % self.HIST_SIZE
        self.hist_count += 1

    def read_history(self, logical_idx: int) -> int:
        """Read from history using CURRENT state (logical index)."""
        if self.hist_count >= self.HIST_SIZE:
            # Buffer is full, wrap around
            phys_idx = (self.hist_wr_ptr + logical_idx) % self.HIST_SIZE
        else:
            # Buffer not full, direct indexing
            phys_idx = logical_idx
        return self.history[phys_idx]

    def read_history_at_start(self, logical_idx: int) -> int:
        """Read from history using SAVED search-start state."""
        if self.hist_count_at_start >= self.HIST_SIZE:
            phys_idx = (self.hist_wr_ptr_at_start + logical_idx) % self.HIST_SIZE
        else:
            phys_idx = logical_idx
        return self.history[phys_idx]

    def find_all_matches(self, byte_val: int) -> Set[int]:
        """Find all current history positions matching byte_val."""
        matches = set()
        hist_len = self.current_hist_len()
        for i in range(hist_len):
            if self.read_history(i) == byte_val:
                matches.add(i)
        return matches

    def commit_pending(self, count: int):
        """Commit first 'count' bytes from pending to history."""
        for i in range(min(count, len(self.pending))):
            self.write_history(self.pending[i])
        self.pending = self.pending[count:]

    def process_byte(self, byte_val: int, is_last: bool = False) -> List[Tuple]:
        """Process one input byte. Returns list of outputs."""
        outputs = []

        if self.debug:
            print(f"Input: {byte_val} (0x{byte_val:02x}) is_last={is_last}")
            self.log_state()

        if not self.searching:
            # IDLE state: look for match start
            self.pending.append(byte_val)

            # Find matches in committed history only
            matches = self.find_all_matches(byte_val)

            if matches:
                # Start searching
                self.searching = True
                self.active_candidates = matches
                self.search_offset = 1
                # Save history state snapshot
                self.hist_count_at_start = self.hist_count
                self.hist_wr_ptr_at_start = self.hist_wr_ptr
                self.log(f"Start search: candidates={len(matches)}")
            else:
                # No match - emit as literal, commit to history
                outputs.append(('LITERAL', byte_val))
                self.commit_pending(1)
                self.log(f"No match, emit literal 0x{byte_val:02x}")

        else:
            # SEARCHING state
            self.pending.append(byte_val)

            # Filter candidates using SAVED history state
            surviving = set()
            hist_len_at_start = min(self.hist_count_at_start, self.HIST_SIZE)

            for addr in self.active_candidates:
                read_pos = addr + self.search_offset
                pattern_len = hist_len_at_start - addr

                if read_pos < hist_len_at_start:
                    # Normal history read
                    hist_byte = self.read_history_at_start(read_pos)
                elif pattern_len > 0:
                    # RLE: pattern repeats
                    pattern_offset = self.search_offset % pattern_len
                    hist_byte = self.read_history_at_start(addr + pattern_offset)
                else:
                    continue

                if hist_byte == byte_val:
                    surviving.add(addr)

            self.log(f"Filter: {len(self.active_candidates)} -> {len(surviving)}")

            if surviving:
                # Candidates survive - keep searching
                self.active_candidates = surviving
                self.search_offset += 1
            else:
                # All candidates died - search ended
                if self.search_offset >= self.MIN_MATCH and self.active_candidates:
                    # Valid match! Use lowest address
                    self.match_addr = min(self.active_candidates)
                    self.match_count = self.search_offset
                    outputs.append(('MATCH', self.match_addr, self.match_count))
                    self.log(f"Match found: addr={self.match_addr}, len={self.match_count}")

                    # Commit matched bytes to history
                    self.commit_pending(self.match_count)

                    # Reset search state
                    self.searching = False
                    self.active_candidates = set()
                    self.search_offset = 0

                    # Process the killing byte (still in pending)
                    if self.pending:
                        last_byte = self.pending[0]
                        self.pending = []
                        sub_outputs = self.process_byte(last_byte, is_last)
                        outputs.extend(sub_outputs)
                else:
                    # Match too short - LAZY MATCHING
                    first_byte = self.pending[0]
                    outputs.append(('LITERAL', first_byte))
                    self.log(f"Search failed (<{self.MIN_MATCH}), emit literal 0x{first_byte:02x}")

                    # Commit first byte
                    self.write_history(first_byte)

                    # Retry with remaining pending bytes
                    remaining = self.pending[1:]
                    self.pending = []
                    self.searching = False
                    self.active_candidates = set()
                    self.search_offset = 0

                    for i, rb in enumerate(remaining):
                        rb_is_last = is_last and (i == len(remaining) - 1)
                        sub_outputs = self.process_byte(rb, rb_is_last)
                        outputs.extend(sub_outputs)

        return outputs

    def flush(self) -> List[Tuple]:
        """Flush any pending state at end of stream."""
        outputs = []

        if self.searching:
            if self.search_offset >= self.MIN_MATCH and self.active_candidates:
                self.match_addr = min(self.active_candidates)
                self.match_count = self.search_offset
                outputs.append(('MATCH', self.match_addr, self.match_count))
                self.commit_pending(self.match_count)
            else:
                for b in self.pending:
                    outputs.append(('LITERAL', b))
                    self.write_history(b)
                self.pending = []

        for b in self.pending:
            outputs.append(('LITERAL', b))
            self.write_history(b)

        self.searching = False
        self.pending = []
        return outputs

    def compress(self, data: bytes) -> List[Tuple]:
        """Compress data and return list of operations."""
        self.reset()
        all_outputs = []

        for i, byte_val in enumerate(data):
            is_last = (i == len(data) - 1)
            outputs = self.process_byte(byte_val, is_last)
            all_outputs.extend(outputs)

        all_outputs.extend(self.flush())
        return all_outputs


def decompress(ops: List[Tuple]) -> bytes:
    """Decompress operations back to original data."""
    HIST_SIZE = _CAM_SIZE  # Read from lz_pkg.sv
    history = [0] * HIST_SIZE
    hist_count = 0
    hist_wr_ptr = 0
    output = []

    def write_hist(byte_val):
        nonlocal hist_count, hist_wr_ptr
        history[hist_wr_ptr] = byte_val
        hist_wr_ptr = (hist_wr_ptr + 1) % HIST_SIZE
        hist_count += 1

    def read_hist_at(logical_idx, saved_count, saved_wr_ptr):
        """Read from history using SAVED state (at match start)."""
        if saved_count >= HIST_SIZE:
            phys_idx = (saved_wr_ptr + logical_idx) % HIST_SIZE
        else:
            phys_idx = logical_idx
        return history[phys_idx]

    for op in ops:
        if op[0] == 'LITERAL':
            byte_val = op[1]
            output.append(byte_val)
            write_hist(byte_val)
        else:  # MATCH
            addr = op[1]
            length = op[2]

            # CRITICAL: Save history state at start of match
            saved_count = hist_count
            saved_wr_ptr = hist_wr_ptr

            hist_len_at_match = min(saved_count, HIST_SIZE)
            pattern_len = hist_len_at_match - addr

            if pattern_len <= 0:
                raise ValueError(f"Invalid match: addr={addr}, hist_len={hist_len_at_match}")

            match_output_start = len(output)

            for i in range(length):
                if i < pattern_len:
                    # Read from history using SAVED state
                    byte_val = read_hist_at(addr + i, saved_count, saved_wr_ptr)
                else:
                    # RLE: read from what we've output in this match
                    offset_in_pattern = i % pattern_len
                    byte_val = output[match_output_start + offset_in_pattern]

                output.append(byte_val)
                write_hist(byte_val)

    return bytes(output)


def test_basic():
    print("=" * 60)
    print("BASIC TESTS")
    print("=" * 60)

    tests = [
        b"ABCDABCD",
        b"ABCDABCDABCD",
        b"hello world hello world",
        b"AAAAAAAAAA",
        b"ABABABABABAB",
        bytes(range(256)) + bytes(range(256)),
        b"xyz" * 100,
    ]

    for i, data in enumerate(tests):
        tracker = MatchTrackerSimple(debug=False)
        ops = tracker.compress(data)
        decompressed = decompress(ops)

        match = decompressed == data
        lit_count = sum(1 for op in ops if op[0] == 'LITERAL')
        match_count = sum(1 for op in ops if op[0] == 'MATCH')

        status = "PASS" if match else "FAIL"
        print(f"Test {i+1}: {status} - {len(data)} bytes, {lit_count} lit, {match_count} match")

        if not match:
            print(f"  Data: {data[:30]}...")
            print(f"  Got:  {decompressed[:30]}...")


def run_single_page_test(data: bytes, page_num: int = 0):
    """Run test on a single page with detailed output."""
    tracker = MatchTrackerSimple(debug=False)
    ops = tracker.compress(data)
    decompressed = decompress(ops)

    match = decompressed == data
    lit_count = sum(1 for op in ops if op[0] == 'LITERAL')
    match_count = sum(1 for op in ops if op[0] == 'MATCH')

    print(f"Page {page_num}: {'PASS' if match else 'FAIL'} - "
          f"{lit_count} lit, {match_count} match")

    if not match:
        for i in range(min(len(data), len(decompressed))):
            if data[i] != decompressed[i]:
                print(f"  First diff at byte {i}: expected 0x{data[i]:02x}, got 0x{decompressed[i]:02x}")
                break
        if len(data) != len(decompressed):
            print(f"  Length: expected {len(data)}, got {len(decompressed)}")

    return match


if __name__ == "__main__":
    import sys

    test_basic()

    if len(sys.argv) > 1:
        filename = sys.argv[1]
        page_size = 4096
        max_pages = int(sys.argv[2]) if len(sys.argv) > 2 else 10

        with open(filename, 'rb') as f:
            data = f.read()

        print(f"\nTesting file: {filename}")
        print(f"File size: {len(data)} bytes")

        passed = 0
        failed = 0

        for page_num in range(min(max_pages, len(data) // page_size)):
            page_data = data[page_num * page_size:(page_num + 1) * page_size]
            if run_single_page_test(page_data, page_num):
                passed += 1
            else:
                failed += 1
                if failed >= 3:
                    print(f"Stopping after {failed} failures")
                    break

        print(f"\nSummary: {passed} passed, {failed} failed")
