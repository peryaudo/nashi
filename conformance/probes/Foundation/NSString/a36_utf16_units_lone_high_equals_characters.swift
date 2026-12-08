// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_a36_utf16_units_lone_high_equals_characters(_ r: Recorder) {
    // A high surrogate followed by "a": against the String of NSString(characters:length:) of the same units.
    let buffer: [UInt16] = [0xD800, 0x61]
    let s = buffer.withUnsafeBufferPointer { String(utf16CodeUnits: $0.baseAddress!, count: 2) }
    let other = NSString(characters: buffer, length: buffer.count) as String
    r.record("equal", s == other)
    r.record("sameUnits", Array(s.utf16) == Array(other.utf16))
}
