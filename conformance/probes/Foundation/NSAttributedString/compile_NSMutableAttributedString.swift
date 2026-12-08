// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSMutableAttributedString and the three initializers it inherits: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSAttributedString_compile_NSMutableAttributedString(_ r: Recorder) {
    let m: NSMutableAttributedString = NSMutableAttributedString(string: "a")
    let n: NSMutableAttributedString = NSMutableAttributedString(string: "a", attributes: [NSAttributedString.Key("k"): NSNumber(value: 1)])
    let c: NSMutableAttributedString = NSMutableAttributedString(attributedString: m)
    let s: NSAttributedString = m
    _ = (n, c, s)
    r.record("compiled", true)
}
