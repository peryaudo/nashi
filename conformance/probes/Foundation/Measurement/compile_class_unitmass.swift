// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Measurement_compile_class_unitmass(_ r: Recorder) {
    let type: UnitMass.Type = UnitMass.self
    _ = type
    let parent: Dimension.Type = UnitMass.self
    _ = parent
    r.record("compiled", true)
}
