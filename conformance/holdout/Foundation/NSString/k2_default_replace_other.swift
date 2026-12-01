// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_k2_default_replace_other(_ r: Recorder) {
    let part = NSRange(location: 2, length: 6)
    let m1 = NSMutableString(string: "mississippi")
    let m2 = NSMutableString(string: "mississippi")
    let c1 = m1.replaceOccurrences(of: "s", with: "o", range: part)
    let c2 = m2.replaceOccurrences(of: "s", with: "o", options: [], range: part)
    r.record("default", [String(c1), m1 as String])
    r.record("empty_options", [String(c2), m2 as String])
}
