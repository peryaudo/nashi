// SPDX-License-Identifier: Apache-2.0
// L2: dataFromPropertyList on an object that is no property list (member nsnull): nil, and the text of the description.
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

func probe_Foundation_PropertyList_l2_obsolete_write_member_nsnull(_ r: Recorder) {
    var desc: NSString? = nil
    let d = PropertyListSerialization.dataFromPropertyList(["a", NSNull()] as [Any], format: .xml, errorDescription: &desc)
    r.record("is_nil", d == nil)
    r.record("description", desc.map { scrub($0 as String) })
}
