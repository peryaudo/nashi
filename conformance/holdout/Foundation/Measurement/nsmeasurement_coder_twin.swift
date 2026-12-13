// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

/// An error as its domain and code only.
private func errorInfo(_ error: any Error) -> [String: Any] {
    let ns = error as NSError
    return ["domain": ns.domain, "code": ns.code]
}

func probe_Foundation_Measurement_nsmeasurement_coder_twin(_ r: Recorder) {
    r.record("supports", NSMeasurement.supportsSecureCoding)
    let original = NSMeasurement(doubleValue: -3.5, unit: UnitMass.stones)
    let cases: [(String, [AnyClass])] = [("full", [NSMeasurement.self, UnitMass.self, UnitConverterLinear.self]),
                                         ("rootOnly", [NSMeasurement.self])]
    for (name, allowed) in cases {
        do {
            let data = try NSKeyedArchiver.archivedData(withRootObject: original, requiringSecureCoding: true)
            let read = try NSKeyedUnarchiver.unarchivedObject(ofClasses: allowed, from: data) as? NSMeasurement
            r.record(name + ".value", read?.doubleValue)
            r.record(name + ".symbol", read?.unit.symbol)
        } catch {
            r.record(name + ".error", errorInfo(error))
        }
    }
}
