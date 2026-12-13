// SPDX-License-Identifier: Apache-2.0
// K1: the range of a result made with no argument.
import Foundation
import ProbeKit

func probe_Foundation_NSRegularExpression_k1_no_argument_result_range(_ r: Recorder) {
    func rg(_ x: NSRange) -> String { x.location == NSNotFound ? "{NSNotFound, \(x.length)}" : "{\(x.location), \(x.length)}" }
    r.record("range", rg(NSTextCheckingResult().range))
}
