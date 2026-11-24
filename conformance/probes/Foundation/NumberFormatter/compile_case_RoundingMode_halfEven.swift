// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_compile_case_RoundingMode_halfEven(_ r: Recorder) {
    let value: NumberFormatter.RoundingMode = .halfEven
    _ = value
    r.record("compiled", true)
}
