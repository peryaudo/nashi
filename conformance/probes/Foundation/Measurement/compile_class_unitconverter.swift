// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Measurement_compile_class_unitconverter(_ r: Recorder) {
    let type: UnitConverter.Type = UnitConverter.self
    _ = type
    let parent: NSObject.Type = UnitConverter.self
    _ = parent
    r.record("compiled", true)
}
