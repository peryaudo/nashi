// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Measurement_compile_class_unitlength(_ r: Recorder) {
    let type: UnitLength.Type = UnitLength.self
    _ = type
    let parent: Dimension.Type = UnitLength.self
    _ = parent
    r.record("compiled", true)
}
