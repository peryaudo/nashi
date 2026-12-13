// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

/// An error as its domain and code only.
private func errorInfo(_ error: any Error) -> [String: Any] {
    let ns = error as NSError
    return ["domain": ns.domain, "code": ns.code]
}

private func bits(_ x: Double) -> String { x.isNaN ? "nan" : String(x.bitPattern, radix: 16) }

func probe_Foundation_Measurement_nsmeasurement_coder_round_trip(_ r: Recorder) {
    let original = NSMeasurement(doubleValue: 7.25, unit: UnitTemperature.celsius)
    let allowed = [NSMeasurement.self, UnitTemperature.self, UnitConverterLinear.self] as [AnyClass]
    do {
        let data = try NSKeyedArchiver.archivedData(withRootObject: original, requiringSecureCoding: true)
        let read = try NSKeyedUnarchiver.unarchivedObject(ofClasses: allowed, from: data) as? NSMeasurement
        r.record("value", read?.doubleValue)
        r.record("symbol", read?.unit.symbol)
        let linear = (read?.unit as? Dimension)?.converter as? UnitConverterLinear
        r.record("constantBits", linear.map { bits($0.constant) })
    } catch {
        r.record("error", errorInfo(error))
    }
}
