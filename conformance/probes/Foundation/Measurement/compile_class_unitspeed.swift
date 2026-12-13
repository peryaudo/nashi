// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Measurement_compile_class_unitspeed(_ r: Recorder) {
    let type: UnitSpeed.Type = UnitSpeed.self
    _ = type
    let parent: Dimension.Type = UnitSpeed.self
    _ = parent
    r.record("compiled", true)
}
