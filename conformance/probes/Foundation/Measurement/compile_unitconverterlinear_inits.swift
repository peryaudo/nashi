// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Measurement_compile_unitconverterlinear_inits(_ r: Recorder) {
    let scale: (Double) -> UnitConverterLinear = UnitConverterLinear.init(coefficient:)
    let affine: (Double, Double) -> UnitConverterLinear = UnitConverterLinear.init(coefficient:constant:)
    _ = (scale, affine)
    r.record("compiled", true)
}
