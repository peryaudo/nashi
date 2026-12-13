// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Measurement_compile_class_unitfrequency(_ r: Recorder) {
    let type: UnitFrequency.Type = UnitFrequency.self
    _ = type
    let parent: Dimension.Type = UnitFrequency.self
    _ = parent
    r.record("compiled", true)
}
