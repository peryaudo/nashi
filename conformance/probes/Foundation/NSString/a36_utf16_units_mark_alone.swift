// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_a36_utf16_units_mark_alone(_ r: Recorder) {
    // U+0301 alone.
    let buffer: [UInt16] = [0x301]
    let s = buffer.withUnsafeBufferPointer { String(utf16CodeUnits: $0.baseAddress!, count: 1) }
    r.record("units", s.utf16.map { Int($0) })
}
