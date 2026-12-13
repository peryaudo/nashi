// SPDX-License-Identifier: Apache-2.0
// Compile: matching with the options left out.
import Foundation
import ProbeKit

func probe_Foundation_NSRegularExpression_h_compile_matching_defaults(_ r: Recorder) {
    func f(_ x: NSRegularExpression, _ g: NSRange) {
        _ = x.matches(in: "", range: g)
        _ = x.firstMatch(in: "", range: g)
        _ = x.numberOfMatches(in: "", range: g)
        _ = x.rangeOfFirstMatch(in: "", range: g)
        x.enumerateMatches(in: "", range: g) { _, _, _ in }
    }
    _ = f
    r.record("compiled", true)
}
