// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

final class MeasurementMemberlessScore: Unit, @unchecked Sendable {}

/// An error as its domain and code only.
private func errorInfo(_ error: any Error) -> [String: Any] {
    let ns = error as NSError
    return ["domain": ns.domain, "code": ns.code]
}

func probe_Foundation_Measurement_unit_secure_memberless_read(_ r: Recorder) {
    let original = MeasurementMemberlessScore(symbol: "goal")
    do {
        let data = try NSKeyedArchiver.archivedData(withRootObject: original, requiringSecureCoding: true)
        r.record("archived", true)
        let read = try NSKeyedUnarchiver.unarchivedObject(ofClasses: [Unit.self] as [AnyClass], from: data) as? Unit
        r.record("read", read != nil)
        r.record("symbol", read?.symbol)
        r.record("isSubclass", read.map { type(of: $0) == MeasurementMemberlessScore.self })
        r.record("isUnitClass", read.map { type(of: $0) == Unit.self })
    } catch {
        r.record("error", errorInfo(error))
    }
}
