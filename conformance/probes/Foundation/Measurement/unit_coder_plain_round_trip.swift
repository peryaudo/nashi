// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

/// An error as its domain and code only.
private func errorInfo(_ error: any Error) -> [String: Any] {
    let ns = error as NSError
    return ["domain": ns.domain, "code": ns.code]
}

func probe_Foundation_Measurement_unit_coder_plain_round_trip(_ r: Recorder) {
    let original = Unit(symbol: "pts")
    do {
        let data = try NSKeyedArchiver.archivedData(withRootObject: original, requiringSecureCoding: true)
        let read = try NSKeyedUnarchiver.unarchivedObject(ofClasses: [Unit.self] as [AnyClass], from: data) as? Unit
        r.record("read", read != nil)
        r.record("symbol", read?.symbol)
        r.record("isEqual", read.map { $0.isEqual(original) })
        r.record("identical", read.map { $0 === original })
        r.record("isUnitClass", read.map { type(of: $0) == Unit.self })
    } catch {
        r.record("error", errorInfo(error))
    }
}
