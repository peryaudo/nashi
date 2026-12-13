// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSRegularExpression.stringByReplacingMatches(in:options:range:withTemplate:).
import Foundation
import ProbeKit

func probe_Foundation_NSRegularExpression_compile_stringByReplacingMatches(_ r: Recorder) {
    let f: (NSRegularExpression) -> (String, NSRegularExpression.MatchingOptions, NSRange, String) -> String = { x in { s, o, g, t in x.stringByReplacingMatches(in: s, options: o, range: g, withTemplate: t) } }
    _ = f
    r.record("compiled", true)
}
