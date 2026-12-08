// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_a36_utf16_units_lone_high(_ r: Recorder) {
    // A high surrogate followed by "a".
    let buffer: [UInt16] = [0xD800, 0x61]
    let s = buffer.withUnsafeBufferPointer { String(utf16CodeUnits: $0.baseAddress!, count: 2) }
    r.record("units", s.utf16.map { Int($0) })
}
