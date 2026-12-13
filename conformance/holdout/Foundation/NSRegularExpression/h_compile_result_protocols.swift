// SPDX-License-Identifier: Apache-2.0
// Compile: the result as existentials of its protocols.
import Foundation
import ProbeKit

func probe_Foundation_NSRegularExpression_h_compile_result_protocols(_ r: Recorder) {
    func f(_ x: NSTextCheckingResult) {
        let a: any NSCopying = x
        let b: any NSSecureCoding = x
        let c: any Hashable = x
        let d: any NSObjectProtocol = x
        _ = (a, b, c, d)
    }
    _ = f
    r.record("compiled", true)
}
