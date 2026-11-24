// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateFormatter_compile_case_Behavior_default(_ r: Recorder) {
    let value: DateFormatter.Behavior = DateFormatter.Behavior.default
    _ = value
    r.record("compiled", true)
}
