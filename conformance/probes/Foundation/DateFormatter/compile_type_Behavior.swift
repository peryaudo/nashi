// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateFormatter_compile_type_Behavior(_ r: Recorder) {
    let type: DateFormatter.Behavior.Type = DateFormatter.Behavior.self
    _ = type
    r.record("compiled", true)
}
