// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponentsFormatter_compile_type_UnitsStyle(_ r: Recorder) {
    let type: DateComponentsFormatter.UnitsStyle.Type = DateComponentsFormatter.UnitsStyle.self
    _ = type
    r.record("compiled", true)
}
