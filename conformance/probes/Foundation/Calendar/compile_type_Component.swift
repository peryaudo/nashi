// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_compile_type_Component(_ r: Recorder) {
    let type: Calendar.Component.Type = Calendar.Component.self
    _ = type
    r.record("compiled", true)
}
