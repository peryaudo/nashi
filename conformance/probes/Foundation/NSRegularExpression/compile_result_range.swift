// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSTextCheckingResult.range.
import Foundation
import ProbeKit

func probe_Foundation_NSRegularExpression_compile_result_range(_ r: Recorder) {
    let path: KeyPath<NSTextCheckingResult, NSRange> = \NSTextCheckingResult.range
    _ = path
    r.record("compiled", true)
}
