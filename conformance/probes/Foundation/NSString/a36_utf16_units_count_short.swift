// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_a36_utf16_units_count_short(_ r: Recorder) {
    // Four units with a count of 2.
    let buffer: [UInt16] = [0x61, 0x62, 0x63, 0x64]
    let s = buffer.withUnsafeBufferPointer { String(utf16CodeUnits: $0.baseAddress!, count: 2) }
    r.record("units", s.utf16.map { Int($0) })
}
