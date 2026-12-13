// SPDX-License-Identifier: Apache-2.0
// Compile: the expression as existentials of its protocols.
import Foundation
import ProbeKit

func probe_Foundation_NSRegularExpression_h_compile_regex_protocols(_ r: Recorder) {
    func f(_ x: NSRegularExpression) {
        let a: any NSCopying = x
        let b: any NSSecureCoding = x
        let c: any CustomStringConvertible = x
        let d: any Sendable = x
        _ = (a, b, c, d)
    }
    _ = f
    r.record("compiled", true)
}
