// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSRegularExpression.matches(in:options:range:).
import Foundation
import ProbeKit

func probe_Foundation_NSRegularExpression_compile_matches(_ r: Recorder) {
    let f: (NSRegularExpression) -> (String, NSRegularExpression.MatchingOptions, NSRange) -> [NSTextCheckingResult] = { x in { s, o, g in x.matches(in: s, options: o, range: g) } }
    _ = f
    r.record("compiled", true)
}
