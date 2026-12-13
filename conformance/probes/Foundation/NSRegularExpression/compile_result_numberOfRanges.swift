// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSTextCheckingResult.numberOfRanges.
import Foundation
import ProbeKit

func probe_Foundation_NSRegularExpression_compile_result_numberOfRanges(_ r: Recorder) {
    let path: KeyPath<NSTextCheckingResult, Int> = \NSTextCheckingResult.numberOfRanges
    _ = path
    r.record("compiled", true)
}
