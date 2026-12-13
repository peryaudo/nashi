// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSRegularExpression.rangeOfFirstMatch(in:options:range:).
import Foundation
import ProbeKit

func probe_Foundation_NSRegularExpression_compile_rangeOfFirstMatch(_ r: Recorder) {
    let f: (NSRegularExpression) -> (String, NSRegularExpression.MatchingOptions, NSRange) -> NSRange = { x in { s, o, g in x.rangeOfFirstMatch(in: s, options: o, range: g) } }
    _ = f
    r.record("compiled", true)
}
