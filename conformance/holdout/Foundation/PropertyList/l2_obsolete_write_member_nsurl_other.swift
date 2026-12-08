// SPDX-License-Identifier: Apache-2.0
// L2: dataFromPropertyList on a dictionary holding an NSURL: nil, and the text of the description.
import Foundation
import ProbeKit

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

func probe_Foundation_PropertyList_l2_obsolete_write_member_nsurl_other(_ r: Recorder) {
    var desc: NSString? = nil
    let d = PropertyListSerialization.dataFromPropertyList(["u": NSURL(string: "https://example.com/d")!] as [String: Any], format: .binary, errorDescription: &desc)
    r.record("is_nil", d == nil)
    r.record("description", desc.map { scrub($0 as String) })
}
