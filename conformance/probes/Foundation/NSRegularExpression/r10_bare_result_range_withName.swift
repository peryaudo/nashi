// SPDX-License-Identifier: Apache-2.0
// R10: range(withName:) of a result made with no argument.
import Foundation
import ProbeKit

func probe_Foundation_NSRegularExpression_r10_bare_result_range_withName(_ r: Recorder) {
    let x = NSTextCheckingResult().range(withName: "group")
    r.record("range", x.location == NSNotFound ? "{NSNotFound, \(x.length)}" : "{\(x.location), \(x.length)}")
}
