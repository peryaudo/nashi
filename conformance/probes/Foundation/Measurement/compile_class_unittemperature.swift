// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Measurement_compile_class_unittemperature(_ r: Recorder) {
    let type: UnitTemperature.Type = UnitTemperature.self
    _ = type
    let parent: Dimension.Type = UnitTemperature.self
    _ = parent
    r.record("compiled", true)
}
