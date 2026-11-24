// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_compile_case_RoundingMode_ceiling(_ r: Recorder) {
    let value: NumberFormatter.RoundingMode = .ceiling
    _ = value
    r.record("compiled", true)
}
