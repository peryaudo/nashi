// SPDX-License-Identifier: Apache-2.0
// Compile: NSRegularExpression.Options as existentials of its protocols.
import Foundation
import ProbeKit

func probe_Foundation_NSRegularExpression_h_compile_options_existentials(_ r: Recorder) {
    let a: any Equatable.Type = NSRegularExpression.Options.self
    let b: any SetAlgebra.Type = NSRegularExpression.Options.self
    let c: any RawRepresentable.Type = NSRegularExpression.Options.self
    let d: any ExpressibleByArrayLiteral.Type = NSRegularExpression.Options.self
    _ = (a, b, c, d)
    r.record("compiled", true)
}
