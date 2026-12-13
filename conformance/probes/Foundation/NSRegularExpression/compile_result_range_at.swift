// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSTextCheckingResult.range(at:).
import Foundation
import ProbeKit

func probe_Foundation_NSRegularExpression_compile_result_range_at(_ r: Recorder) {
    let f: (NSTextCheckingResult) -> (Int) -> NSRange = { x in { i in x.range(at: i) } }
    _ = f
    r.record("compiled", true)
}
