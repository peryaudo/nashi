// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Measurement_compile_class_unitpower(_ r: Recorder) {
    let type: UnitPower.Type = UnitPower.self
    _ = type
    let parent: Dimension.Type = UnitPower.self
    _ = parent
    r.record("compiled", true)
}
