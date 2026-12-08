// SPDX-License-Identifier: Apache-2.0
// X13: the XML output for a string with e-acute: the first three bytes, UTF-8 decoding, and that every line ending is a single line feed.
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

func probe_Foundation_PropertyList_x13_utf8_no_bom(_ r: Recorder) {
    let d = try? PropertyListSerialization.data(fromPropertyList: ["caf\u{E9}"], format: .xml, options: 0)
    r.record("ok", d != nil)
    guard let d else { return }
    r.record("first_three", hex(d.prefix(3)))
    r.record("decodes_utf8", String(data: d, encoding: .utf8) != nil)
    r.record("has_cr", d.contains(13))
    r.record("last_byte", d.last.map { Int($0) })
}
