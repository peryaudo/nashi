// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_a36_utf16_units_mark_first_z_h(_ r: Recorder) {
    // U+0300 before "z", "y".
    let buffer: [UInt16] = [0x300, 0x7A, 0x79]
    let s = buffer.withUnsafeBufferPointer { String(utf16CodeUnits: $0.baseAddress!, count: 3) }
    r.record("units", s.utf16.map { Int($0) })
}
