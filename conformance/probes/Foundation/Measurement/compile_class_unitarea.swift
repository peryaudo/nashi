// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Measurement_compile_class_unitarea(_ r: Recorder) {
    let type: UnitArea.Type = UnitArea.self
    _ = type
    let parent: Dimension.Type = UnitArea.self
    _ = parent
    r.record("compiled", true)
}
