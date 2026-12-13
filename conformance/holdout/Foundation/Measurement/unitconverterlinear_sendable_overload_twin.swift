// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

// Requiring the conformance does not build, so two overloads ask which one the static type selects.
private func isSendable<T>(_ value: T) -> Bool { false }
private func isSendable<T: Sendable>(_ value: T) -> Bool { true }

func probe_Foundation_Measurement_unitconverterlinear_sendable_overload_twin(_ r: Recorder) {
    let linear = UnitConverterLinear(coefficient: 8, constant: 5)
    let base: UnitConverter = UnitMass.grams.converter
    let unit: Unit = UnitDuration.minutes
    r.record("linear", isSendable(linear))
    r.record("base", isSendable(base))
    r.record("unit", isSendable(unit))
}
