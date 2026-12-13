// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

private final class Score: Unit, @unchecked Sendable {}

/// An error as its domain and code only.
private func errorInfo(_ error: any Error) -> [String: Any] {
    let ns = error as NSError
    return ["domain": ns.domain, "code": ns.code]
}

func probe_Foundation_Measurement_unit_secure_subclass_read(_ r: Recorder) {
    let original = Score(symbol: "goal")
    do {
        let data = try NSKeyedArchiver.archivedData(withRootObject: original, requiringSecureCoding: true)
        r.record("archived", true)
        let read = try NSKeyedUnarchiver.unarchivedObject(ofClasses: [Unit.self] as [AnyClass], from: data) as? Unit
        r.record("read", read != nil)
        r.record("symbol", read?.symbol)
        r.record("isSubclass", read.map { type(of: $0) == Score.self })
        r.record("isUnitClass", read.map { type(of: $0) == Unit.self })
    } catch {
        r.record("error", errorInfo(error))
    }
}
