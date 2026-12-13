// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSTextCheckingResult.regularExpression.
import Foundation
import ProbeKit

func probe_Foundation_NSRegularExpression_compile_result_regularExpression(_ r: Recorder) {
    let path: KeyPath<NSTextCheckingResult, NSRegularExpression?> = \NSTextCheckingResult.regularExpression
    _ = path
    r.record("compiled", true)
}
