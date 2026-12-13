// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSTextCheckingResult.adjustingRanges(offset:).
import Foundation
import ProbeKit

func probe_Foundation_NSRegularExpression_compile_result_adjustingRanges(_ r: Recorder) {
    let f: (NSTextCheckingResult) -> (Int) -> NSTextCheckingResult = { x in { o in x.adjustingRanges(offset: o) } }
    _ = f
    r.record("compiled", true)
}
