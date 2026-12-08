// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_a36_utf16_units_lone_low_first_h(_ r: Recorder) {
    // A low surrogate followed by "x", with a count of 2 of three units.
    let buffer: [UInt16] = [0xDFFF, 0x78, 0x79]
    let s = buffer.withUnsafeBufferPointer { String(utf16CodeUnits: $0.baseAddress!, count: 2) }
    r.record("units", s.utf16.map { Int($0) })
}
