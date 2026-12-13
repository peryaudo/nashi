// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_format_c_string_mac_roman(_ r: Recorder) {
    let bytes: [CChar] = [0x41, CChar(bitPattern: 0x8E), 0x42, 0]
    let s = bytes.withUnsafeBufferPointer { b in String(format: "[%4.2s]", b.baseAddress!) }
    r.record("precision", s.unicodeScalars.map { Int($0.value) })
    let t = bytes.withUnsafeBufferPointer { b in String(format: "[%s]", b.baseAddress!) }
    r.record("whole", t.unicodeScalars.map { Int($0.value) })
    let n = String(format: "[%4.2s]", Int(0))
    r.record("null", n)
}
