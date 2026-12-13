// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

/// An error as its domain and code only.
private func errorInfo(_ error: any Error) -> [String: Any] {
    let ns = error as NSError
    return ["domain": ns.domain, "code": ns.code]
}

private func bits(_ x: Double) -> String { x.isNaN ? "nan" : String(x.bitPattern, radix: 16) }

func probe_Foundation_Measurement_unit_coder_round_trip_twin(_ r: Recorder) {
    let custom = UnitMass(symbol: "bag", converter: UnitConverterLinear(coefficient: 22.5, constant: 0.5))
    let originals: [(String, Unit)] = [("plain", Unit(symbol: "goals")), ("custom", custom), ("celsius", UnitTemperature.celsius)]
    let allowed = [Unit.self, UnitMass.self, UnitTemperature.self, UnitConverterLinear.self] as [AnyClass]
    for (name, original) in originals {
        do {
            let data = try NSKeyedArchiver.archivedData(withRootObject: original, requiringSecureCoding: true)
            let read = try NSKeyedUnarchiver.unarchivedObject(ofClasses: allowed, from: data) as? Unit
            r.record(name + ".symbol", read?.symbol)
            r.record(name + ".isEqual", read.map { $0.isEqual(original) })
            r.record(name + ".identical", read.map { $0 === original })
            r.record(name + ".sameClass", read.map { type(of: $0) == type(of: original) })
            let linear = (read as? Dimension)?.converter as? UnitConverterLinear
            r.record(name + ".coefficientBits", linear.map { bits($0.coefficient) })
            r.record(name + ".constantBits", linear.map { bits($0.constant) })
        } catch {
            r.record(name + ".error", errorInfo(error))
        }
    }
}
