// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Measurement_compile_class_dimension(_ r: Recorder) {
    let type: Dimension.Type = Dimension.self
    _ = type
    let parent: Unit.Type = Dimension.self
    _ = parent
    r.record("compiled", true)
}
