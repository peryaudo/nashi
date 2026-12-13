// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSRegularExpression.numberOfMatches(in:options:range:).
import Foundation
import ProbeKit

func probe_Foundation_NSRegularExpression_compile_numberOfMatches(_ r: Recorder) {
    let f: (NSRegularExpression) -> (String, NSRegularExpression.MatchingOptions, NSRange) -> Int = { x in { s, o, g in x.numberOfMatches(in: s, options: o, range: g) } }
    _ = f
    r.record("compiled", true)
}
