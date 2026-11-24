// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_compile_type_Behavior(_ r: Recorder) {
    let type: NumberFormatter.Behavior.Type = NumberFormatter.Behavior.self
    _ = type
    r.record("compiled", true)
}
