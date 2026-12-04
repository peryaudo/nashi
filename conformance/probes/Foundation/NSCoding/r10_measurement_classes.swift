// SPDX-License-Identifier: Apache-2.0
// R10: NSMeasurement of 2.5 meters read with ofClasses [NSMeasurement, UnitLength]: doubleValue,
// unit symbol, and whether the unit is === UnitLength.meters.
import Foundation
import ProbeKit

/// An error as its domain and code only.
private func errorInfo(_ error: (any Error)?) -> [String: Any]? {
    guard let error = error else { return nil }
    let ns = error as NSError
    return ["domain": ns.domain, "code": ns.code]
}

func probe_Foundation_NSCoding_r10_measurement_classes(_ r: Recorder) {
    let root = NSMeasurement(doubleValue: 2.5, unit: UnitLength.meters)

    var archived = false
    var data = Data()
    do {
        data = try NSKeyedArchiver.archivedData(withRootObject: root, requiringSecureCoding: true)
        archived = true
    } catch {
        r.record("archive_error", errorInfo(error))
    }
    r.record("archived", archived)
    var threw = false
    var caught: (any Error)? = nil
    var result: Any? = nil
    do {
        result = try NSKeyedUnarchiver.unarchivedObject(ofClasses: [NSMeasurement.self, UnitLength.self] as [AnyClass], from: data)
    } catch {
        threw = true
        caught = error
    }
    r.record("threw", threw)
    r.record("error", errorInfo(caught))

    let measurement = result as? NSMeasurement
    r.record("value", measurement?.doubleValue)
    r.record("symbol", measurement?.unit.symbol)
    r.record("unit_identical", measurement.map { $0.unit === UnitLength.meters })
}
