// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

private final class Lap: Unit, @unchecked Sendable {}

/// An error as its domain and code only.
private func errorInfo(_ error: any Error) -> [String: Any] {
    let ns = error as NSError
    return ["domain": ns.domain, "code": ns.code]
}

func probe_Foundation_Measurement_unit_secure_read_twin(_ r: Recorder) {
    r.record("subclassSupports", Lap.supportsSecureCoding)
    r.record("massSupports", UnitMass.supportsSecureCoding)
    do {
        let data = try NSKeyedArchiver.archivedData(withRootObject: [Lap(symbol: "lap")] as NSArray, requiringSecureCoding: true)
        let read = try NSKeyedUnarchiver.unarchivedObject(ofClasses: [NSArray.self, Unit.self] as [AnyClass], from: data) as? [Unit]
        r.record("symbols", read.map { $0.map { $0.symbol } })
        r.record("isSubclass", read.map { $0.map { type(of: $0) == Lap.self } })
    } catch {
        r.record("error", errorInfo(error))
    }
}
