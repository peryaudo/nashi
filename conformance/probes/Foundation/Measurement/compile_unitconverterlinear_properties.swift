// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Measurement_compile_unitconverterlinear_properties(_ r: Recorder) {
    let coefficient: KeyPath<UnitConverterLinear, Double> = \UnitConverterLinear.coefficient
    let constant: KeyPath<UnitConverterLinear, Double> = \UnitConverterLinear.constant
    r.record("coefficientWritable", coefficient is WritableKeyPath<UnitConverterLinear, Double>)
    r.record("constantWritable", constant is WritableKeyPath<UnitConverterLinear, Double>)
}
