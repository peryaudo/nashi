// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Measurement_compile_class_unitpressure(_ r: Recorder) {
    let type: UnitPressure.Type = UnitPressure.self
    _ = type
    let parent: Dimension.Type = UnitPressure.self
    _ = parent
    r.record("compiled", true)
}
