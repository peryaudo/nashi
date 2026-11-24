// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Measurement_compile_class_unitduration(_ r: Recorder) {
    let type: UnitDuration.Type = UnitDuration.self
    _ = type
    let parent: Dimension.Type = UnitDuration.self
    _ = parent
    r.record("compiled", true)
}
