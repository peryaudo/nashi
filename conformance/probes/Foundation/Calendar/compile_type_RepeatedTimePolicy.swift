// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_compile_type_RepeatedTimePolicy(_ r: Recorder) {
    let type: Calendar.RepeatedTimePolicy.Type = Calendar.RepeatedTimePolicy.self
    _ = type
    r.record("compiled", true)
}
