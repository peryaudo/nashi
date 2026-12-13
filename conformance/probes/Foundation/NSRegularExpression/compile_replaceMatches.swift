// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSRegularExpression.replaceMatches(in:options:range:withTemplate:).
import Foundation
import ProbeKit

func probe_Foundation_NSRegularExpression_compile_replaceMatches(_ r: Recorder) {
    let f: (NSRegularExpression) -> (NSMutableString, NSRegularExpression.MatchingOptions, NSRange, String) -> Int = { x in { s, o, g, t in x.replaceMatches(in: s, options: o, range: g, withTemplate: t) } }
    _ = f
    r.record("compiled", true)
}
