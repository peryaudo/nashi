// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_format_utf16_string_precision(_ r: Recorder) {
    let units: [UInt16] = [0xD83D, 0xDE00, 0x0061, 0x0000]
    let s = units.withUnsafeBufferPointer { b in String(format: "[%4.2S]", b.baseAddress!) }
    r.record("value", s.unicodeScalars.map { Int($0.value) })
    let t = units.withUnsafeBufferPointer { b in String(format: "[%S]", b.baseAddress!) }
    r.record("whole", t.unicodeScalars.map { Int($0.value) })
}
