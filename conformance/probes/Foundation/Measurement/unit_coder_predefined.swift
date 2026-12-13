// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

/// An error as its domain and code only.
private func errorInfo(_ error: any Error) -> [String: Any] {
    let ns = error as NSError
    return ["domain": ns.domain, "code": ns.code]
}

func probe_Foundation_Measurement_unit_coder_predefined(_ r: Recorder) {
    do {
        let data = try NSKeyedArchiver.archivedData(withRootObject: UnitMass.grams, requiringSecureCoding: true)
        let read = try NSKeyedUnarchiver.unarchivedObject(ofClasses: [UnitMass.self, UnitConverterLinear.self] as [AnyClass], from: data) as? UnitMass
        r.record("grams.read", read != nil)
        r.record("grams.identical", read.map { $0 === UnitMass.grams })
        r.record("grams.isEqual", read.map { $0.isEqual(UnitMass.grams) })
    } catch {
        r.record("grams.error", errorInfo(error))
    }
    do {
        let data = try NSKeyedArchiver.archivedData(withRootObject: UnitLength.kilometers, requiringSecureCoding: true)
        let read = try NSKeyedUnarchiver.unarchivedObject(ofClass: Unit.self, from: data)
        r.record("kilometers.read", read != nil)
        r.record("kilometers.symbol", read?.symbol)
    } catch {
        r.record("kilometers.error", errorInfo(error))
    }
}
