// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSTextCheckingResult.regularExpressionCheckingResult(ranges:count:regularExpression:).
import Foundation
import ProbeKit

func probe_Foundation_NSRegularExpression_compile_result_regularExpressionCheckingResult(_ r: Recorder) {
    let f: (NSRangePointer, Int, NSRegularExpression) -> NSTextCheckingResult = NSTextCheckingResult.regularExpressionCheckingResult(ranges:count:regularExpression:)
    _ = f
    r.record("compiled", true)
}
