// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSTextCheckingResult.range(withName:).
import Foundation
import ProbeKit

func probe_Foundation_NSRegularExpression_compile_result_range_withName(_ r: Recorder) {
    let f: (NSTextCheckingResult) -> (String) -> NSRange = { x in { n in x.range(withName: n) } }
    _ = f
    r.record("compiled", true)
}
