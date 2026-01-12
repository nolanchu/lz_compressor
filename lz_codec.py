"""
LZ77-variant Codec Reference Implementation
============================================

This is a Python reference implementation of the custom LZ77 codec defined in
the Chisel hardware design. It is intended as a specification reference for
creating a SystemVerilog implementation.

Key Format Details:
-------------------
1. ESCAPE CHARACTER: A designated byte value (default: 0x67 = 103) signals encodings
2. LITERAL ESCAPING: Escape characters in literal data are doubled (e.g., 0x67 -> 0x67 0x67)
3. BACK-REFERENCE: escape + confirmation_byte + [optional continuation bytes]

Encoding Header Layout (for characterBits=8, camSize=1016):
-----------------------------------------------------------
Total header: 3 bytes (24 bits)

  Byte 0: [7:0] = escape_character (8 bits)
  
  Byte 1: [7]   = confirmation bit = NOT(escape_character[7])
          [6:0] = cam_address[9:3]  (upper 7 bits of 10-bit address)
  
  Byte 2: [7:5] = cam_address[2:0]  (lower 3 bits of 10-bit address)
          [4:0] = base_length[4:0]  (5-bit length field)

The confirmation bit guarantees that byte 1 can NEVER equal the escape character,
which is how we distinguish:
  - Encoding: escape + (byte with MSB != escape's MSB) + ...
  - Escaped literal: escape + escape

Length Encoding:
----------------
  actual_length = minCharsToEncode + base_length_field
  
  If base_length_field has ALL bits set (e.g., 31 for 5 bits), the encoding
  CONTINUES with additional bytes:
    - 0xFF = add 255 to length, continue reading
    - 0x00-0xFE = add this value to length, STOP

CAM Address Semantics:
----------------------
  address = 0: oldest byte in history window (camSize-1 positions ago)
  address = camSize-1: most recent byte (1 position ago)
  
  Offset from current position = camSize - address

Overlapping Matches (RLE-like):
-------------------------------
  If offset < match_length, the match overlaps with itself.
  Bytes are copied one at a time, so patterns repeat.
  Example: If history[-1] = 'A', then match(address=camSize-1, length=5) 
           produces "AAAAA"
"""

import math
from dataclasses import dataclass
from typing import List, Tuple, Optional


@dataclass
class LZParameters:
    """Parameters matching the Chisel Parameters class."""
    
    character_bits: int = 8
    cam_size: int = 1016
    escape_character: int = 103  # 0x67 = 'g'
    min_chars_to_encode: int = 4
    max_chars_to_encode: int = 4095
    
    def __post_init__(self):
        """Compute derived parameters (matching Chisel logic)."""
        # Bits needed to index into CAM (ceil(log2(cam_size)))
        self.cam_size_idx_bits = (self.cam_size - 1).bit_length()
        
        # Minimum encoding size in characters (bytes)
        # Formula: ((characterBits + 1 + camSize.idxBits) / characterBits) + 1
        # This is integer division
        self.min_encoding_chars = (
            (self.character_bits + 1 + self.cam_size_idx_bits) // self.character_bits
        ) + 1
        
        # Total bits in minimum encoding
        self.min_encoding_bits = self.min_encoding_chars * self.character_bits
        
        # Bits for length field in minimum encoding
        # Total - escape - confirmation - address
        self.min_encoding_length_bits = (
            self.min_encoding_bits - self.character_bits - 1 - self.cam_size_idx_bits
        )
        
        # Maximum value in length field
        self.max_length_field_value = (1 << self.min_encoding_length_bits) - 1
        
        # Additional chars per continuation byte (2^characterBits - 1 = 255 for 8-bit)
        self.extra_char_length_increase = (1 << self.character_bits) - 1
        
        # Maximum chars encodable in minimum encoding (no continuation)
        # When length field = max-1 (not all 1s), we get this many chars
        self.max_chars_in_min_encoding = (
            self.min_chars_to_encode + self.max_length_field_value - 1
        )
        
        self._validate()
    
    def _validate(self):
        """Validate parameters (matching Chisel assertions)."""
        if self.character_bits <= 0:
            raise ValueError(f"character_bits must be positive: {self.character_bits}")
        
        max_char_value = (1 << self.character_bits) - 1
        if not (0 <= self.escape_character <= max_char_value):
            raise ValueError(
                f"escape_character {self.escape_character} not representable "
                f"in {self.character_bits} bits"
            )
        
        if self.min_chars_to_encode < 1:
            raise ValueError("min_chars_to_encode must be at least 1")
    
    def print_params(self):
        """Print all parameters for debugging."""
        print(f"=== LZ Codec Parameters ===")
        print(f"character_bits:             {self.character_bits}")
        print(f"cam_size:                   {self.cam_size}")
        print(f"cam_size_idx_bits:          {self.cam_size_idx_bits}")
        print(f"escape_character:           {self.escape_character} (0x{self.escape_character:02X})")
        print(f"min_chars_to_encode:        {self.min_chars_to_encode}")
        print(f"max_chars_to_encode:        {self.max_chars_to_encode}")
        print(f"min_encoding_chars:         {self.min_encoding_chars}")
        print(f"min_encoding_bits:          {self.min_encoding_bits}")
        print(f"min_encoding_length_bits:   {self.min_encoding_length_bits}")
        print(f"max_length_field_value:     {self.max_length_field_value}")
        print(f"extra_char_length_increase: {self.extra_char_length_increase}")
        print(f"max_chars_in_min_encoding:  {self.max_chars_in_min_encoding}")


class LZEncoder:
    """
    LZ77 Encoder matching the Chisel LZCompressor + CAM + Encoder modules.
    """
    
    def __init__(self, params: LZParameters = None):
        self.params = params or LZParameters()
        self.history: List[int] = []  # Circular buffer of past bytes
    
    def _find_best_match(self, data: bytes, pos: int) -> Tuple[int, int]:
        """
        Find the best (longest) match in history for data starting at pos.
        
        Returns:
            (cam_address, match_length) where:
            - cam_address: index into history (0=oldest, len-1=newest)
            - match_length: number of matching bytes (0 if no match)
        """
        if len(self.history) == 0:
            return (0, 0)
        
        best_address = 0
        best_length = 0
        
        available = len(data) - pos
        max_match = min(available, self.params.max_chars_to_encode)
        
        # Search through history
        # In hardware, this is done by CAM (Content Addressable Memory)
        history_len = len(self.history)
        
        for hist_idx in range(history_len):
            # hist_idx is the CAM address (0 = oldest)
            match_len = 0
            
            while match_len < max_match:
                # Position in history to read from
                # As we output bytes, they become available for back-reference
                read_pos = hist_idx + match_len
                
                if read_pos < history_len:
                    # Reading from existing history
                    hist_byte = self.history[read_pos]
                else:
                    # Overlapping match: read from what we've already matched
                    # This enables RLE-like compression
                    overlap_idx = read_pos - history_len
                    if overlap_idx >= match_len:
                        break  # Can't read what we haven't matched yet
                    # Read from the match itself (data we're encoding)
                    hist_byte = data[pos + overlap_idx]
                
                if data[pos + match_len] == hist_byte:
                    match_len += 1
                else:
                    break
            
            if match_len > best_length:
                best_length = match_len
                best_address = hist_idx
        
        # Only return match if it meets minimum length threshold
        if best_length >= self.params.min_chars_to_encode:
            return (best_address, best_length)
        else:
            return (0, 0)
    
    def _encode_match(self, cam_address: int, match_length: int) -> bytes:
        """
        Encode a back-reference match into bytes.
        
        Header format (24 bits for camSize=1016):
          [escape:8][confirmation:1][address:10][length:5]
        
        Continuation format:
          0xFF = add 255 to length, continue
          0x00-0xFE = add this value, stop
        """
        p = self.params
        
        # Calculate base length field
        base_length = match_length - p.min_chars_to_encode
        
        # Clamp to max field value (continuation needed if clamped to all-1s)
        length_field = min(base_length, p.max_length_field_value)
        needs_continuation = (length_field == p.max_length_field_value)
        
        # Build the header as a single integer
        # Order: escape (MSB) | confirmation | address | length (LSB)
        escape = p.escape_character
        confirmation = (~escape >> (p.character_bits - 1)) & 1  # NOT of MSB
        
        header_int = (
            (escape << (p.min_encoding_bits - p.character_bits)) |
            (confirmation << (p.min_encoding_bits - p.character_bits - 1)) |
            (cam_address << p.min_encoding_length_bits) |
            length_field
        )
        
        # Extract bytes from MSB to LSB
        header_bytes = []
        for i in range(p.min_encoding_chars - 1, -1, -1):
            byte_val = (header_int >> (i * p.character_bits)) & ((1 << p.character_bits) - 1)
            header_bytes.append(byte_val)
        
        result = bytes(header_bytes)
        
        # Handle continuation bytes if needed
        if needs_continuation:
            remaining = match_length - p.max_chars_in_min_encoding - 1
            
            while remaining > p.extra_char_length_increase:
                result += bytes([p.extra_char_length_increase])  # 0xFF
                remaining -= p.extra_char_length_increase
            
            # Final byte (0x00 to 0xFE)
            result += bytes([remaining])
        
        return result
    
    def _escape_literal(self, byte_val: int) -> bytes:
        """
        Escape a literal byte. Escape characters are doubled.
        """
        if byte_val == self.params.escape_character:
            return bytes([byte_val, byte_val])
        else:
            return bytes([byte_val])
    
    def encode(self, data: bytes) -> bytes:
        """
        Compress input data using LZ77 encoding.
        
        Args:
            data: Input bytes to compress
            
        Returns:
            Compressed bytes
        """
        self.history = []
        result = bytearray()
        pos = 0
        
        while pos < len(data):
            # Try to find a match in history
            cam_address, match_length = self._find_best_match(data, pos)
            
            if match_length >= self.params.min_chars_to_encode:
                # Output encoding
                encoding = self._encode_match(cam_address, match_length)
                result.extend(encoding)
                
                # Add matched bytes to history
                for i in range(match_length):
                    self._add_to_history(data[pos + i])
                
                pos += match_length
            else:
                # Output literal (with escaping)
                literal = self._escape_literal(data[pos])
                result.extend(literal)
                
                # Add byte to history
                self._add_to_history(data[pos])
                pos += 1
        
        return bytes(result)
    
    def _add_to_history(self, byte_val: int):
        """Add a byte to the history buffer, maintaining cam_size limit."""
        self.history.append(byte_val)
        if len(self.history) > self.params.cam_size:
            self.history.pop(0)


class LZDecoder:
    """
    LZ77 Decoder matching the Chisel LZDecompressor module.
    """
    
    def __init__(self, params: LZParameters = None):
        self.params = params or LZParameters()
        self.history: List[int] = []
    
    def _is_encoding_start(self, data: bytes, pos: int) -> bool:
        """
        Determine if position starts an encoding (vs escaped literal).
        
        Encoding: escape + (byte with different MSB than escape)
        Escaped literal: escape + escape
        """
        if pos + 1 >= len(data):
            return False
        
        p = self.params
        first = data[pos]
        second = data[pos + 1]
        
        if first != p.escape_character:
            return False
        
        # Check confirmation bit (MSB of second byte != MSB of escape)
        escape_msb = (p.escape_character >> (p.character_bits - 1)) & 1
        second_msb = (second >> (p.character_bits - 1)) & 1
        
        return escape_msb != second_msb
    
    def _decode_header(self, data: bytes, pos: int) -> Tuple[int, int, bool, int]:
        """
        Decode an encoding header.
        
        Returns:
            (cam_address, base_length, needs_continuation, bytes_consumed)
        """
        p = self.params
        
        if pos + p.min_encoding_chars > len(data):
            raise ValueError(f"Incomplete encoding header at position {pos}")
        
        # Reconstruct the header integer
        header_int = 0
        for i in range(p.min_encoding_chars):
            header_int = (header_int << p.character_bits) | data[pos + i]
        
        # Extract fields (from LSB)
        length_field = header_int & p.max_length_field_value
        header_int >>= p.min_encoding_length_bits
        
        cam_address = header_int & ((1 << p.cam_size_idx_bits) - 1)
        # Remaining bits are confirmation and escape (we don't need them)
        
        base_length = p.min_chars_to_encode + length_field
        needs_continuation = (length_field == p.max_length_field_value)
        
        return (cam_address, base_length, needs_continuation, p.min_encoding_chars)
    
    def _decode_continuation(self, data: bytes, pos: int, 
                              current_length: int) -> Tuple[int, int]:
        """
        Decode continuation bytes after header.
        
        Returns:
            (final_length, bytes_consumed)
        """
        p = self.params
        length = current_length
        consumed = 0
        
        while pos + consumed < len(data):
            byte_val = data[pos + consumed]
            consumed += 1
            
            if byte_val == p.extra_char_length_increase:  # 0xFF
                # Continue: add 255 and read more
                length += p.extra_char_length_increase
            else:
                # Terminal byte: add value and stop
                length += byte_val
                break
        
        return (length, consumed)
    
    def _copy_from_history(self, cam_address: int, length: int) -> bytes:
        """
        Copy bytes from history buffer, handling overlapping matches.
        
        Args:
            cam_address: Index into history (0=oldest)
            length: Number of bytes to copy
            
        Returns:
            Copied bytes
        """
        result = bytearray()
        history_len = len(self.history)
        
        for i in range(length):
            read_pos = cam_address + i
            
            if read_pos < history_len:
                # Read from existing history
                byte_val = self.history[read_pos]
            else:
                # Overlapping match: read from output we just produced
                overlap_idx = read_pos - history_len
                byte_val = result[overlap_idx]
            
            result.append(byte_val)
        
        return bytes(result)
    
    def decode(self, data: bytes) -> bytes:
        """
        Decompress LZ77 encoded data.
        
        Args:
            data: Compressed bytes
            
        Returns:
            Decompressed bytes
        """
        self.history = []
        result = bytearray()
        pos = 0
        
        while pos < len(data):
            if data[pos] == self.params.escape_character:
                if pos + 1 >= len(data):
                    raise ValueError(f"Incomplete escape sequence at end of data")
                
                if self._is_encoding_start(data, pos):
                    # Decode back-reference encoding
                    cam_address, length, needs_cont, consumed = self._decode_header(data, pos)
                    pos += consumed
                    
                    if needs_cont:
                        length, cont_consumed = self._decode_continuation(data, pos, length)
                        pos += cont_consumed
                    
                    # Copy from history
                    copied = self._copy_from_history(cam_address, length)
                    result.extend(copied)
                    
                    # Add to history
                    for b in copied:
                        self._add_to_history(b)
                else:
                    # Escaped literal: two escape characters -> one escape byte
                    if data[pos + 1] != self.params.escape_character:
                        raise ValueError(
                            f"Invalid escape sequence at position {pos}: "
                            f"expected {self.params.escape_character:02X}, "
                            f"got {data[pos+1]:02X}"
                        )
                    
                    result.append(self.params.escape_character)
                    self._add_to_history(self.params.escape_character)
                    pos += 2
            else:
                # Regular literal
                result.append(data[pos])
                self._add_to_history(data[pos])
                pos += 1
        
        return bytes(result)
    
    def _add_to_history(self, byte_val: int):
        """Add a byte to the history buffer, maintaining cam_size limit."""
        self.history.append(byte_val)
        if len(self.history) > self.params.cam_size:
            self.history.pop(0)


def format_encoding_breakdown(params: LZParameters, cam_address: int, 
                               match_length: int) -> str:
    """
    Format a detailed breakdown of an encoding for debugging.
    """
    p = params
    
    # Calculate fields
    base_length = match_length - p.min_chars_to_encode
    length_field = min(base_length, p.max_length_field_value)
    needs_continuation = (length_field == p.max_length_field_value)
    
    escape = p.escape_character
    confirmation = (~escape >> (p.character_bits - 1)) & 1
    
    lines = [
        f"=== Encoding Breakdown ===",
        f"Match: address={cam_address}, length={match_length}",
        f"",
        f"Header ({p.min_encoding_chars} bytes, {p.min_encoding_bits} bits):",
        f"  escape_character:  0x{escape:02X} ({escape})",
        f"  confirmation_bit:  {confirmation} (= NOT escape[{p.character_bits-1}])",
        f"  cam_address:       {cam_address} ({p.cam_size_idx_bits} bits)",
        f"  length_field:      {length_field} ({p.min_encoding_length_bits} bits)",
        f"  needs_continuation: {needs_continuation}",
    ]
    
    # Build header bytes
    header_int = (
        (escape << (p.min_encoding_bits - p.character_bits)) |
        (confirmation << (p.min_encoding_bits - p.character_bits - 1)) |
        (cam_address << p.min_encoding_length_bits) |
        length_field
    )
    
    lines.append(f"")
    lines.append(f"Header bytes:")
    for i in range(p.min_encoding_chars - 1, -1, -1):
        byte_val = (header_int >> (i * p.character_bits)) & 0xFF
        byte_idx = p.min_encoding_chars - 1 - i
        lines.append(f"  Byte {byte_idx}: 0x{byte_val:02X} ({byte_val:3d}) = {byte_val:08b}")
    
    if needs_continuation:
        remaining = match_length - p.max_chars_in_min_encoding - 1
        lines.append(f"")
        lines.append(f"Continuation bytes (remaining={remaining}):")
        cont_idx = p.min_encoding_chars
        while remaining > p.extra_char_length_increase:
            lines.append(f"  Byte {cont_idx}: 0xFF (255) - continue, add 255")
            remaining -= p.extra_char_length_increase
            cont_idx += 1
        lines.append(f"  Byte {cont_idx}: 0x{remaining:02X} ({remaining:3d}) - terminal")
    
    return "\n".join(lines)


def run_tests():
    """Run basic sanity tests."""
    params = LZParameters()
    params.print_params()
    print()
    
    encoder = LZEncoder(params)
    decoder = LZDecoder(params)
    
    # Test 1: Simple text with repetition
    print("=== Test 1: Simple repetition ===")
    test1 = b"ABCDABCDABCD"
    compressed1 = encoder.encode(test1)
    decompressed1 = decoder.decode(compressed1)
    print(f"Original:     {test1}")
    print(f"Compressed:   {compressed1.hex()}")
    print(f"Decompressed: {decompressed1}")
    print(f"Match: {test1 == decompressed1}")
    print()
    
    # Test 2: Escape character handling
    print("=== Test 2: Escape character (0x67 = 'g') ===")
    test2 = b"goggles"
    encoder2 = LZEncoder(params)
    decoder2 = LZDecoder(params)
    compressed2 = encoder2.encode(test2)
    decompressed2 = decoder2.decode(compressed2)
    print(f"Original:     {test2}")
    print(f"Compressed:   {compressed2.hex()} = {list(compressed2)}")
    print(f"Decompressed: {decompressed2}")
    print(f"Match: {test2 == decompressed2}")
    print()
    
    # Test 3: RLE-like pattern (should use overlapping match)
    print("=== Test 3: RLE pattern ===")
    test3 = b"AAAAAAAAAA"  # 10 A's
    encoder3 = LZEncoder(params)
    decoder3 = LZDecoder(params)
    compressed3 = encoder3.encode(test3)
    decompressed3 = decoder3.decode(compressed3)
    print(f"Original:     {test3} (length {len(test3)})")
    print(f"Compressed:   {compressed3.hex()}")
    print(f"Decompressed: {decompressed3}")
    print(f"Match: {test3 == decompressed3}")
    print()
    
    # Test 4: Long match requiring continuation
    print("=== Test 4: Long match (continuation bytes) ===")
    test4 = b"XY" * 50  # 100 bytes, pattern repeats
    encoder4 = LZEncoder(params)
    decoder4 = LZDecoder(params)
    compressed4 = encoder4.encode(test4)
    decompressed4 = decoder4.decode(compressed4)
    print(f"Original length:     {len(test4)}")
    print(f"Compressed length:   {len(compressed4)}")
    print(f"Compressed:          {compressed4.hex()}")
    print(f"Decompressed length: {len(decompressed4)}")
    print(f"Match: {test4 == decompressed4}")
    print()
    
    # Test 5: Show encoding breakdown
    print("=== Test 5: Encoding breakdown examples ===")
    print(format_encoding_breakdown(params, cam_address=500, match_length=10))
    print()
    print(format_encoding_breakdown(params, cam_address=500, match_length=40))
    print()
    print(format_encoding_breakdown(params, cam_address=1015, match_length=300))
    
    # Test 6: Random data round-trip
    print("\n=== Test 6: Random data round-trip ===")
    import random
    random.seed(42)
    test6 = bytes([random.randint(0, 255) for _ in range(1000)])
    encoder6 = LZEncoder(params)
    decoder6 = LZDecoder(params)
    compressed6 = encoder6.encode(test6)
    decompressed6 = decoder6.decode(compressed6)
    print(f"Original length:     {len(test6)}")
    print(f"Compressed length:   {len(compressed6)}")
    print(f"Decompressed length: {len(decompressed6)}")
    print(f"Match: {test6 == decompressed6}")


def verify_encoding_bytes(params: LZParameters, cam_address: int, 
                          match_length: int, expected_bytes: bytes) -> bool:
    """
    Verify that encoding produces expected bytes.
    Useful for validating against hardware test vectors.
    """
    encoder = LZEncoder(params)
    # Need to populate history for a valid encoding
    encoder.history = list(range(params.cam_size))
    
    actual = encoder._encode_match(cam_address, match_length)
    
    if actual != expected_bytes:
        print(f"MISMATCH for address={cam_address}, length={match_length}")
        print(f"  Expected: {expected_bytes.hex()}")
        print(f"  Actual:   {actual.hex()}")
        return False
    return True


def run_edge_case_tests():
    """Test edge cases specifically."""
    params = LZParameters()
    
    print("\n=== Edge Case Tests ===")
    
    # Edge case 1: Minimum match length
    print("\nTest: Minimum match length (4)")
    encoder = LZEncoder(params)
    test = b"ABCDABCD"
    compressed = encoder.encode(test)
    decoder = LZDecoder(params)
    decompressed = decoder.decode(compressed)
    print(f"  Original: {test}")
    print(f"  Compressed: {compressed.hex()}")
    print(f"  Match: {test == decompressed}")
    
    # Edge case 2: Match at maximum length field (no continuation)
    print(f"\nTest: Max length without continuation ({params.max_chars_in_min_encoding})")
    encoder2 = LZEncoder(params)
    pattern = b"AB"
    repeat_count = params.max_chars_in_min_encoding // 2 + 1
    test2 = pattern * repeat_count
    compressed2 = encoder2.encode(test2)
    decoder2 = LZDecoder(params)
    decompressed2 = decoder2.decode(compressed2)
    print(f"  Original length: {len(test2)}")
    print(f"  Compressed: {compressed2.hex()}")
    print(f"  Match: {test2 == decompressed2}")
    
    # Edge case 3: Match exactly at continuation boundary
    print(f"\nTest: Exactly at continuation boundary ({params.max_chars_in_min_encoding + 1})")
    encoder3 = LZEncoder(params)
    test3 = b"AB" * ((params.max_chars_in_min_encoding + 1) // 2 + 2)
    compressed3 = encoder3.encode(test3)
    decoder3 = LZDecoder(params)
    decompressed3 = decoder3.decode(compressed3)
    print(f"  Original length: {len(test3)}")
    print(f"  Compressed: {compressed3.hex()}")
    print(f"  Match: {test3 == decompressed3}")
    
    # Edge case 4: Very long match (multiple continuation bytes)
    print(f"\nTest: Very long match (600 bytes, multiple continuations)")
    encoder4 = LZEncoder(params)
    test4 = b"XY" * 300
    compressed4 = encoder4.encode(test4)
    decoder4 = LZDecoder(params)
    decompressed4 = decoder4.decode(compressed4)
    print(f"  Original length: {len(test4)}")
    print(f"  Compressed: {compressed4.hex()}")
    print(f"  Compressed length: {len(compressed4)}")
    print(f"  Match: {test4 == decompressed4}")
    
    # Edge case 5: All escape characters
    print(f"\nTest: All escape characters")
    encoder5 = LZEncoder(params)
    test5 = bytes([params.escape_character] * 10)
    compressed5 = encoder5.encode(test5)
    decoder5 = LZDecoder(params)
    decompressed5 = decoder5.decode(compressed5)
    print(f"  Original: {test5.hex()}")
    print(f"  Compressed: {compressed5.hex()}")
    print(f"  Match: {test5 == decompressed5}")
    
    # Edge case 6: Maximum address
    print(f"\nTest: Match at maximum address ({params.cam_size - 1})")
    encoder6 = LZEncoder(params)
    # Create data where match will be at end of history window
    filler = bytes(range(256)) * (params.cam_size // 256 + 1)
    filler = filler[:params.cam_size - 4]
    test6 = filler + b"TEST" + b"TEST"
    compressed6 = encoder6.encode(test6)
    decoder6 = LZDecoder(params)
    decompressed6 = decoder6.decode(compressed6)
    print(f"  Original length: {len(test6)}")
    print(f"  Compressed length: {len(compressed6)}")
    print(f"  Match: {test6 == decompressed6}")
    
    # Edge case 7: Overlapping RLE pattern
    print(f"\nTest: Overlapping match (RLE: ABABAB from AB)")
    encoder7 = LZEncoder(params)
    test7 = b"AB" * 20  # 40 bytes, should encode as AB + back-reference
    compressed7 = encoder7.encode(test7)
    decoder7 = LZDecoder(params)
    decompressed7 = decoder7.decode(compressed7)
    print(f"  Original: {test7[:20]}...")
    print(f"  Compressed: {compressed7.hex()}")
    print(f"  Compressed length: {len(compressed7)}")
    print(f"  Match: {test7 == decompressed7}")


def decode_with_trace(data: bytes, params: LZParameters = None) -> Tuple[bytes, List[str]]:
    """
    Decode with detailed trace output for debugging.
    
    Returns:
        (decompressed_data, trace_lines)
    """
    params = params or LZParameters()
    history: List[int] = []
    result = bytearray()
    trace = []
    pos = 0
    
    def add_to_history(byte_val: int):
        history.append(byte_val)
        if len(history) > params.cam_size:
            history.pop(0)
    
    while pos < len(data):
        trace.append(f"[pos={pos:4d}] Input: 0x{data[pos]:02X}", )
        
        if data[pos] == params.escape_character:
            if pos + 1 >= len(data):
                trace.append(f"         ERROR: Incomplete escape at end")
                break
            
            second = data[pos + 1]
            escape_msb = (params.escape_character >> (params.character_bits - 1)) & 1
            second_msb = (second >> (params.character_bits - 1)) & 1
            
            if escape_msb != second_msb:
                # This is an encoding
                trace.append(f"         -> ENCODING (confirmation bit valid)")
                
                # Decode header
                header_int = 0
                for i in range(params.min_encoding_chars):
                    header_int = (header_int << params.character_bits) | data[pos + i]
                
                length_field = header_int & params.max_length_field_value
                cam_address = (header_int >> params.min_encoding_length_bits) & ((1 << params.cam_size_idx_bits) - 1)
                base_length = params.min_chars_to_encode + length_field
                needs_cont = (length_field == params.max_length_field_value)
                
                trace.append(f"         Header: address={cam_address}, base_length={base_length}, continuation={needs_cont}")
                
                pos += params.min_encoding_chars
                match_length = base_length
                
                if needs_cont:
                    cont_trace = []
                    while pos < len(data):
                        byte_val = data[pos]
                        pos += 1
                        if byte_val == params.extra_char_length_increase:
                            match_length += params.extra_char_length_increase
                            cont_trace.append(f"0xFF (+255)")
                        else:
                            match_length += byte_val
                            cont_trace.append(f"0x{byte_val:02X} (+{byte_val}, terminal)")
                            break
                    trace.append(f"         Continuation: {', '.join(cont_trace)}")
                
                trace.append(f"         Final match_length={match_length}")
                
                # Copy from history
                copied = []
                history_len = len(history)
                for i in range(match_length):
                    read_pos = cam_address + i
                    if read_pos < history_len:
                        byte_val = history[read_pos]
                    else:
                        overlap_idx = read_pos - history_len
                        byte_val = copied[overlap_idx]
                    copied.append(byte_val)
                
                result.extend(copied)
                for b in copied:
                    add_to_history(b)
                
                if match_length <= 20:
                    trace.append(f"         Output: {bytes(copied)}")
                else:
                    trace.append(f"         Output: {bytes(copied[:10])}... ({match_length} bytes)")
            
            else:
                # Escaped literal
                trace.append(f"         -> ESCAPED LITERAL (0x{params.escape_character:02X} 0x{params.escape_character:02X})")
                result.append(params.escape_character)
                add_to_history(params.escape_character)
                pos += 2
        else:
            # Regular literal
            trace.append(f"         -> LITERAL")
            result.append(data[pos])
            add_to_history(data[pos])
            pos += 1
    
    trace.append(f"[DONE] Total output: {len(result)} bytes")
    return bytes(result), trace


def print_bitfield_documentation():
    """Print detailed bitfield documentation for various CAM sizes."""
    print("\n" + "=" * 70)
    print("ENCODING BITFIELD DOCUMENTATION")
    print("=" * 70)
    
    for cam_size in [1016, 4088, 256, 65536]:
        try:
            p = LZParameters(cam_size=cam_size)
        except ValueError as e:
            print(f"\ncam_size={cam_size}: Invalid ({e})")
            continue
        
        print(f"\n--- cam_size = {cam_size} ---")
        print(f"cam_size_idx_bits:        {p.cam_size_idx_bits}")
        print(f"min_encoding_chars:       {p.min_encoding_chars} bytes")
        print(f"min_encoding_bits:        {p.min_encoding_bits} bits")
        print(f"min_encoding_length_bits: {p.min_encoding_length_bits} bits")
        print(f"max_chars_in_min_encoding: {p.max_chars_in_min_encoding}")
        
        # Show bit layout
        print(f"\nBitfield layout ({p.min_encoding_bits} bits total):")
        bit_pos = p.min_encoding_bits - 1
        
        print(f"  [{bit_pos}:{bit_pos - p.character_bits + 1}] = escape ({p.character_bits} bits)")
        bit_pos -= p.character_bits
        
        print(f"  [{bit_pos}] = confirmation (1 bit) = NOT(escape[{p.character_bits-1}])")
        bit_pos -= 1
        
        print(f"  [{bit_pos}:{bit_pos - p.cam_size_idx_bits + 1}] = cam_address ({p.cam_size_idx_bits} bits)")
        bit_pos -= p.cam_size_idx_bits
        
        print(f"  [{bit_pos}:0] = base_length ({p.min_encoding_length_bits} bits)")
        
        print(f"\nByte layout:")
        remaining_bits = p.min_encoding_bits
        byte_idx = 0
        fields = [
            (f"escape", p.character_bits),
            (f"confirmation", 1),
            (f"address", p.cam_size_idx_bits),
            (f"length", p.min_encoding_length_bits),
        ]
        
        field_idx = 0
        field_bits_used = 0
        
        for byte_idx in range(p.min_encoding_chars):
            byte_contents = []
            bits_in_byte = 0
            
            while bits_in_byte < 8 and field_idx < len(fields):
                field_name, field_bits = fields[field_idx]
                field_bits_remaining = field_bits - field_bits_used
                bits_to_use = min(8 - bits_in_byte, field_bits_remaining)
                
                if field_bits_remaining > bits_to_use:
                    # Partial field
                    high_bit = field_bits - field_bits_used - 1
                    low_bit = high_bit - bits_to_use + 1
                    byte_contents.append(f"{field_name}[{high_bit}:{low_bit}]")
                else:
                    # Complete field or final part
                    if field_bits_used > 0:
                        byte_contents.append(f"{field_name}[{field_bits - field_bits_used - 1}:0]")
                    else:
                        byte_contents.append(f"{field_name}[{field_bits-1}:0]")
                
                bits_in_byte += bits_to_use
                field_bits_used += bits_to_use
                
                if field_bits_used >= field_bits:
                    field_idx += 1
                    field_bits_used = 0
            
            print(f"  Byte {byte_idx}: {' | '.join(byte_contents)}")


if __name__ == "__main__":
    run_tests()
    run_edge_case_tests()
    print_bitfield_documentation()
    
    # Show trace example
    print("\n" + "=" * 70)
    print("DECODE TRACE EXAMPLE")
    print("=" * 70)
    params = LZParameters()
    encoder = LZEncoder(params)
    test_data = b"ABCDABCDABCD"
    compressed = encoder.encode(test_data)
    print(f"\nOriginal: {test_data}")
    print(f"Compressed: {compressed.hex()}")
    print(f"\nDecode trace:")
    decompressed, trace = decode_with_trace(compressed, params)
    for line in trace:
        print(line)
    print(f"\nDecompressed: {decompressed}")
