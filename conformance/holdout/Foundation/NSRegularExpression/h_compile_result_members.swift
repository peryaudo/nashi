// SPDX-License-Identifier: Apache-2.0
// Compile: the result's members read through a function.
import Foundation
import ProbeKit

func probe_Foundation_NSRegularExpression_h_compile_result_members(_ r: Recorder) {
    func f(_ x: NSTextCheckingResult) -> (NSRange, UInt64, Int, NSRegularExpression?) { (x.range, x.resultType.rawValue, x.numberOfRanges, x.regularExpression) }
    _ = f
    r.record("compiled", true)
}
