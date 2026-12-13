// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

/// An error as its domain and code only.
private func errorInfo(_ error: any Error) -> [String: Any] {
    let ns = error as NSError
    return ["domain": ns.domain, "code": ns.code]
}

func probe_Foundation_Measurement_unit_secure_in_array(_ r: Recorder) {
    let original = [Unit(symbol: "pts"), Unit(symbol: "goal")] as NSArray
    do {
        let data = try NSKeyedArchiver.archivedData(withRootObject: original, requiringSecureCoding: true)
        let read = try NSKeyedUnarchiver.unarchivedObject(ofClasses: [NSArray.self, Unit.self] as [AnyClass], from: data) as? [Unit]
        r.record("symbols", read.map { $0.map { $0.symbol } })
    } catch {
        r.record("error", errorInfo(error))
    }
}
