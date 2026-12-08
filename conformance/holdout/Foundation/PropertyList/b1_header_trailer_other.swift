// SPDX-License-Identifier: Apache-2.0
// B1: the binary output for the root [:]: the first eight bytes, the length, the last 32 bytes.
import Foundation
import ProbeKit

/// Lower-case hexadecimal digits of the bytes.
private func hex(_ d: Data) -> String {
    let digits = Array("0123456789abcdef")
    var s = ""
    for b in d {
        s.append(digits[Int(b >> 4)])
        s.append(digits[Int(b & 15)])
    }
    return s
}

func probe_Foundation_PropertyList_b1_header_trailer_other(_ r: Recorder) {
    let d = try? PropertyListSerialization.data(fromPropertyList: [String: Any](), format: .binary, options: 0)
    r.record("ok", d != nil)
    guard let d else { return }
    r.record("header", String(data: d.prefix(8), encoding: .isoLatin1))
    r.record("length", d.count)
    r.record("trailer", hex(d.suffix(32)))
    r.record("hex", hex(d))
}
