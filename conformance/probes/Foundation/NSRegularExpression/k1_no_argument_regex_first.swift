// SPDX-License-Identifier: Apache-2.0
// K1: a first match of an expression made with no argument.
import Foundation
import ProbeKit

func probe_Foundation_NSRegularExpression_k1_no_argument_regex_first(_ r: Recorder) {
    func rg(_ x: NSRange) -> String { x.location == NSNotFound ? "{NSNotFound, \(x.length)}" : "{\(x.location), \(x.length)}" }
    r.record("range", rg(NSRegularExpression().rangeOfFirstMatch(in: "abc", range: NSRange(location: 0, length: 3))))
}
