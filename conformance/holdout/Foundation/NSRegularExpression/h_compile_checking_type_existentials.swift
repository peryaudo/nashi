// SPDX-License-Identifier: Apache-2.0
// Compile: NSTextCheckingResult.CheckingType as existentials of its protocols.
import Foundation
import ProbeKit

func probe_Foundation_NSRegularExpression_h_compile_checking_type_existentials(_ r: Recorder) {
    let a: any Equatable.Type = NSTextCheckingResult.CheckingType.self
    let b: any SetAlgebra.Type = NSTextCheckingResult.CheckingType.self
    let c: any RawRepresentable.Type = NSTextCheckingResult.CheckingType.self
    let d: any ExpressibleByArrayLiteral.Type = NSTextCheckingResult.CheckingType.self
    _ = (a, b, c, d)
    r.record("compiled", true)
}
