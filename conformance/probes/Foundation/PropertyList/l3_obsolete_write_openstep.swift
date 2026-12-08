// SPDX-License-Identifier: Apache-2.0
// L3: dataFromPropertyList in the format openStep: the data or nil, and the description (may end the process).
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

/// The text with every run of hexadecimal digits after "0x" replaced by "?", so that no address is recorded.
private func scrub(_ s: String) -> String {
    var out = ""
    let chars = Array(s)
    var i = 0
    while i < chars.count {
        if chars[i] == "0", i + 1 < chars.count, chars[i + 1] == "x", i + 2 < chars.count, chars[i + 2].isHexDigit {
            out += "0x?"
            i += 2
            while i < chars.count, chars[i].isHexDigit { i += 1 }
            continue
        }
        out.append(chars[i])
        i += 1
    }
    return out
}

func probe_Foundation_PropertyList_l3_obsolete_write_openstep(_ r: Recorder) {
    var desc: NSString? = nil
    let d = PropertyListSerialization.dataFromPropertyList(["a", "b"], format: .openStep, errorDescription: &desc)
    r.record("is_nil", d == nil)
    r.record("hex", d.map(hex))
    r.record("description", desc.map { scrub($0 as String) })
}
