// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_compile_case_Behavior_default(_ r: Recorder) {
    let value: NumberFormatter.Behavior = .default
    _ = value
    r.record("compiled", true)
}
