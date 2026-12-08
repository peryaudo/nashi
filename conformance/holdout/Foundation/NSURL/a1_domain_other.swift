// SPDX-License-Identifier: Apache-2.0
// A1: every code point U+0001 to U+007F inside the component.
import Foundation
import ProbeKit

func probe_Foundation_NSURL_a1_domain_other(_ r: Recorder) {
    func scalar(_ v: UInt32) -> String { String(Character(Unicode.Scalar(v)!)) }
    guard let n = NSURL(string: "http://example.org/p") else {
        r.record("unwrapped_n", false)
        return
    }
    var values: [String?] = []
    for v in UInt32(1)...UInt32(127) {
        values.append(n.appendingPathComponent("x" + scalar(v) + "y", isDirectory: false)?.absoluteString)
    }
    r.record("absoluteStrings", values)
}
