// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_a36_utf16_units_lone_low_last(_ r: Recorder) {
    // "a" followed by a low surrogate.
    let buffer: [UInt16] = [0x61, 0xDC00]
    let s = buffer.withUnsafeBufferPointer { String(utf16CodeUnits: $0.baseAddress!, count: 2) }
    r.record("units", s.utf16.map { Int($0) })
}
