// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSRegularExpression.enumerateMatches(in:options:range:using:).
import Foundation
import ProbeKit

func probe_Foundation_NSRegularExpression_compile_enumerateMatches(_ r: Recorder) {
    let f: (NSRegularExpression) -> (String, NSRegularExpression.MatchingOptions, NSRange) -> Void = { x in { s, o, g in x.enumerateMatches(in: s, options: o, range: g) { (_: NSTextCheckingResult?, _: NSRegularExpression.MatchingFlags, _: UnsafeMutablePointer<ObjCBool>) in } } }
    _ = f
    r.record("compiled", true)
}
