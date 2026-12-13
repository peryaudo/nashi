// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Measurement_compile_unitconverterlinear_conformances(_ r: Recorder) {
    func secureCoding<T: NSSecureCoding>(_ type: T.Type) -> Bool { true }
    func sendable<T: Sendable>(_ type: T.Type) -> Bool { true }
    r.record("secureCoding", secureCoding(UnitConverterLinear.self))
    r.record("sendable", sendable(UnitConverterLinear.self))
}
