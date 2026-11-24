// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_compile_type_Identifier(_ r: Recorder) {
    let type: Calendar.Identifier.Type = Calendar.Identifier.self
    _ = type
    r.record("compiled", true)
}
