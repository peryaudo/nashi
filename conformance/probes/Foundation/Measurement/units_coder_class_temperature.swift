// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

/// An error as its domain and code only.
private func errorInfo(_ error: any Error) -> [String: Any] {
    let ns = error as NSError
    return ["domain": ns.domain, "code": ns.code]
}

func probe_Foundation_Measurement_units_coder_class_temperature(_ r: Recorder) {
    let units: [(String, Dimension, AnyClass)] = [
        ("kelvin", UnitTemperature.kelvin, UnitTemperature.self),
        ("celsius", UnitTemperature.celsius, UnitTemperature.self),
        ("fahrenheit", UnitTemperature.fahrenheit, UnitTemperature.self),
    ]
    let allowed = [UnitTemperature.self, UnitConverterLinear.self] as [AnyClass]
    for (name, original, declared) in units {
        do {
            let data = try NSKeyedArchiver.archivedData(withRootObject: original, requiringSecureCoding: true)
            let read = try NSKeyedUnarchiver.unarchivedObject(ofClasses: allowed, from: data) as? Dimension
            r.record(name + ".originalIsDeclared", type(of: original) == declared)
            r.record(name + ".readIsDeclared", read.map { type(of: $0) == declared })
            r.record(name + ".sameClass", read.map { type(of: $0) == type(of: original) })
        } catch {
            r.record(name + ".error", errorInfo(error))
        }
    }
}
