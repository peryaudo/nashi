// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Measurement_compile_class_unit(_ r: Recorder) {
    let type: Unit.Type = Unit.self
    _ = type
    let parent: NSObject.Type = Unit.self
    _ = parent
    r.record("compiled", true)
}
