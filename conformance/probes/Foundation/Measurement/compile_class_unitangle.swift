// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Measurement_compile_class_unitangle(_ r: Recorder) {
    let type: UnitAngle.Type = UnitAngle.self
    _ = type
    let parent: Dimension.Type = UnitAngle.self
    _ = parent
    r.record("compiled", true)
}
