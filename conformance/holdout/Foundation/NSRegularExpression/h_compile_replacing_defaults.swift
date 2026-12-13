// SPDX-License-Identifier: Apache-2.0
// Compile: replacing with the options left out.
import Foundation
import ProbeKit

func probe_Foundation_NSRegularExpression_h_compile_replacing_defaults(_ r: Recorder) {
    func f(_ x: NSRegularExpression, _ s: NSMutableString, _ g: NSRange) {
        _ = x.replaceMatches(in: s, range: g, withTemplate: "")
        _ = x.stringByReplacingMatches(in: "", range: g, withTemplate: "")
    }
    _ = f
    r.record("compiled", true)
}
