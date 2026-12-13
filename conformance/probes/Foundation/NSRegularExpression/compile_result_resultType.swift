// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSTextCheckingResult.resultType.
import Foundation
import ProbeKit

func probe_Foundation_NSRegularExpression_compile_result_resultType(_ r: Recorder) {
    let path: KeyPath<NSTextCheckingResult, NSTextCheckingResult.CheckingType> = \NSTextCheckingResult.resultType
    _ = path
    r.record("compiled", true)
}
