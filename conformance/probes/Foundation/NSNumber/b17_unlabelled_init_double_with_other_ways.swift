// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSNumber_b17_unlabelled_init_double_with_other_ways(_ r: Recorder) {
    let literal: NSNumber = 5.5
    r.record("fromLiteral5_5", String(Double(literal)))
    let inexact = NSNumber(value: Int64(9_007_199_254_740_993))
    r.record("unlabelledTwoPow53Plus1", String(Double(inexact)))
    r.record("castTwoPow53Plus1", (inexact as? Double).map { String($0) } ?? "nil")
}
