// SPDX-License-Identifier: Apache-2.0
// Compile: range lookups and adjustment.
import Foundation
import ProbeKit

func probe_Foundation_NSRegularExpression_h_compile_result_lookups(_ r: Recorder) {
    func f(_ x: NSTextCheckingResult) -> (NSRange, NSRange, NSTextCheckingResult) { (x.range(at: 0), x.range(withName: "n"), x.adjustingRanges(offset: 1)) }
    _ = f
    r.record("compiled", true)
}
