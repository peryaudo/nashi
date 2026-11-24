// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Measurement_compile_class_unitconverterlinear(_ r: Recorder) {
    let type: UnitConverterLinear.Type = UnitConverterLinear.self
    _ = type
    let parent: UnitConverter.Type = UnitConverterLinear.self
    _ = parent
    r.record("compiled", true)
}
