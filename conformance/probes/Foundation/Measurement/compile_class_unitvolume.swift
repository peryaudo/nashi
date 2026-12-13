// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Measurement_compile_class_unitvolume(_ r: Recorder) {
    let type: UnitVolume.Type = UnitVolume.self
    _ = type
    let parent: Dimension.Type = UnitVolume.self
    _ = parent
    r.record("compiled", true)
}
