// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_k2_default_replace(_ r: Recorder) {
    let part = NSRange(location: 1, length: 4)
    let m1 = NSMutableString(string: "banana")
    let m2 = NSMutableString(string: "banana")
    let c1 = m1.replaceOccurrences(of: "a", with: "o", range: part)
    let c2 = m2.replaceOccurrences(of: "a", with: "o", options: [], range: part)
    r.record("default", [String(c1), m1 as String])
    r.record("empty_options", [String(c2), m2 as String])
}
