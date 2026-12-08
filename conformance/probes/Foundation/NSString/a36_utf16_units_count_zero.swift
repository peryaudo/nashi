// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_a36_utf16_units_count_zero(_ r: Recorder) {
    // Three units with a count of 0.
    let buffer: [UInt16] = [0x61, 0x62, 0x63]
    let s = buffer.withUnsafeBufferPointer { String(utf16CodeUnits: $0.baseAddress!, count: 0) }
    r.record("units", s.utf16.map { Int($0) })
}
