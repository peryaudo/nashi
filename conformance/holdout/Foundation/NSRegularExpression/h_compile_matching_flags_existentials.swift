// SPDX-License-Identifier: Apache-2.0
// Compile: NSRegularExpression.MatchingFlags as existentials of its protocols.
import Foundation
import ProbeKit

func probe_Foundation_NSRegularExpression_h_compile_matching_flags_existentials(_ r: Recorder) {
    let a: any Equatable.Type = NSRegularExpression.MatchingFlags.self
    let b: any SetAlgebra.Type = NSRegularExpression.MatchingFlags.self
    let c: any RawRepresentable.Type = NSRegularExpression.MatchingFlags.self
    let d: any ExpressibleByArrayLiteral.Type = NSRegularExpression.MatchingFlags.self
    _ = (a, b, c, d)
    r.record("compiled", true)
}
