// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_a36_utf16_units_abc(_ r: Recorder) {
    // "a", "b", "c", all three units.
    let buffer: [UInt16] = [0x61, 0x62, 0x63]
    let s = buffer.withUnsafeBufferPointer { String(utf16CodeUnits: $0.baseAddress!, count: 3) }
    r.record("units", s.utf16.map { Int($0) })
}
