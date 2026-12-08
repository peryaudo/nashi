// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_a36_utf16_units_mark_first(_ r: Recorder) {
    // U+0301 before "a": the text starts with a mark.
    let buffer: [UInt16] = [0x301, 0x61]
    let s = buffer.withUnsafeBufferPointer { String(utf16CodeUnits: $0.baseAddress!, count: 2) }
    r.record("units", s.utf16.map { Int($0) })
}
