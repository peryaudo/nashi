// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_m11_after_changes_hash_h(_ r: Recorder) {
    func ns(_ s: String) -> NSString { NSString(string: s) }
    let m = NSMutableString(string: "abc")
    m.append("de")
    m.replaceCharacters(in: NSRange(location: 0, length: 1), with: "A")
    let s = ns("Abcde")
    r.record("equal", m.hash == s.hash)
}
