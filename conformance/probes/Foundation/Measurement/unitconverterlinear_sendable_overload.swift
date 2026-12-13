// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

// Requiring the conformance does not build, so two overloads ask which one the type selects.
private func isSendable<T>(_ type: T.Type) -> Bool { false }
private func isSendable<T: Sendable>(_ type: T.Type) -> Bool { true }

func probe_Foundation_Measurement_unitconverterlinear_sendable_overload(_ r: Recorder) {
    r.record("linear", isSendable(UnitConverterLinear.self))
    r.record("base", isSendable(UnitConverter.self))
    r.record("unit", isSendable(Unit.self))
}
