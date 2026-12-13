// SPDX-License-Identifier: Apache-2.0
// Compile: NSRegularExpression.MatchingOptions as existentials of its protocols.
import Foundation
import ProbeKit

func probe_Foundation_NSRegularExpression_h_compile_matching_options_existentials(_ r: Recorder) {
    let a: any Equatable.Type = NSRegularExpression.MatchingOptions.self
    let b: any SetAlgebra.Type = NSRegularExpression.MatchingOptions.self
    let c: any RawRepresentable.Type = NSRegularExpression.MatchingOptions.self
    let d: any ExpressibleByArrayLiteral.Type = NSRegularExpression.MatchingOptions.self
    _ = (a, b, c, d)
    r.record("compiled", true)
}
