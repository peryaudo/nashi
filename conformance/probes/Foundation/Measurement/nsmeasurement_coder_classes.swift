// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

/// An error as its domain and code only.
private func errorInfo(_ error: any Error) -> [String: Any] {
    let ns = error as NSError
    return ["domain": ns.domain, "code": ns.code]
}

func probe_Foundation_Measurement_nsmeasurement_coder_classes(_ r: Recorder) {
    let original = NSMeasurement(doubleValue: 3, unit: Unit(symbol: "pts"))
    do {
        let data = try NSKeyedArchiver.archivedData(withRootObject: original, requiringSecureCoding: true)
        let read = try NSKeyedUnarchiver.unarchivedObject(ofClasses: [NSMeasurement.self] as [AnyClass], from: data) as? NSMeasurement
        r.record("read", read != nil)
        r.record("symbol", read?.unit.symbol)
    } catch {
        r.record("error", errorInfo(error))
    }
    do {
        let length = NSMeasurement(doubleValue: 3, unit: UnitLength.feet)
        let data = try NSKeyedArchiver.archivedData(withRootObject: length, requiringSecureCoding: true)
        let read = try NSKeyedUnarchiver.unarchivedObject(ofClasses: [NSMeasurement.self] as [AnyClass], from: data) as? NSMeasurement
        r.record("dimension.read", read != nil)
        r.record("dimension.symbol", read?.unit.symbol)
    } catch {
        r.record("dimension.error", errorInfo(error))
    }
}
