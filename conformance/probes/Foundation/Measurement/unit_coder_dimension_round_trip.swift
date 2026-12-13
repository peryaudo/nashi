// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

/// An error as its domain and code only.
private func errorInfo(_ error: any Error) -> [String: Any] {
    let ns = error as NSError
    return ["domain": ns.domain, "code": ns.code]
}

private func bits(_ x: Double) -> String { x.isNaN ? "nan" : String(x.bitPattern, radix: 16) }

func probe_Foundation_Measurement_unit_coder_dimension_round_trip(_ r: Recorder) {
    let custom = UnitLength(symbol: "hand", converter: UnitConverterLinear(coefficient: 0.1016))
    let originals: [(String, Dimension)] = [("custom", custom), ("fahrenheit", UnitTemperature.fahrenheit)]
    let allowed = [UnitLength.self, UnitTemperature.self, UnitConverterLinear.self] as [AnyClass]
    for (name, original) in originals {
        do {
            let data = try NSKeyedArchiver.archivedData(withRootObject: original, requiringSecureCoding: true)
            let read = try NSKeyedUnarchiver.unarchivedObject(ofClasses: allowed, from: data) as? Dimension
            r.record(name + ".read", read != nil)
            r.record(name + ".symbol", read?.symbol)
            let linear = read?.converter as? UnitConverterLinear
            r.record(name + ".coefficientBits", linear.map { bits($0.coefficient) })
            r.record(name + ".constantBits", linear.map { bits($0.constant) })
            r.record(name + ".isEqual", read.map { $0.isEqual(original) })
            r.record(name + ".sameClass", read.map { type(of: $0) == type(of: original) })
        } catch {
            r.record(name + ".error", errorInfo(error))
        }
    }
}
