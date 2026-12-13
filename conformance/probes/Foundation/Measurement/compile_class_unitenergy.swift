// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Measurement_compile_class_unitenergy(_ r: Recorder) {
    let type: UnitEnergy.Type = UnitEnergy.self
    _ = type
    let parent: Dimension.Type = UnitEnergy.self
    _ = parent
    r.record("compiled", true)
}
