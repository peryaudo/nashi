// SPDX-License-Identifier: Apache-2.0
// Compile: the factory of a result called.
import Foundation
import ProbeKit

func probe_Foundation_NSRegularExpression_h_compile_factory_call(_ r: Recorder) {
    func f(_ x: NSRegularExpression, _ g: NSRangePointer) -> NSTextCheckingResult {
        NSTextCheckingResult.regularExpressionCheckingResult(ranges: g, count: 1, regularExpression: x)
    }
    _ = f
    r.record("compiled", true)
}
