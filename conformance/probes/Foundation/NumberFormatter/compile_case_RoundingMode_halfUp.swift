// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_compile_case_RoundingMode_halfUp(_ r: Recorder) {
    let value: NumberFormatter.RoundingMode = .halfUp
    _ = value
    r.record("compiled", true)
}
