// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

final class MeasurementUncodedTally: Unit, @unchecked Sendable {}

/// An error as its domain and code only.
private func errorInfo(_ error: any Error) -> [String: Any] {
    let ns = error as NSError
    return ["domain": ns.domain, "code": ns.code]
}

func probe_Foundation_Measurement_unit_secure_named_before_encode(_ r: Recorder) {
    let original = MeasurementUncodedTally(symbol: "mark")
    let archiver = NSKeyedArchiver(requiringSecureCoding: true)
    archiver.setClassName("probe.unit_secure_named_before_encode.Unit", for: MeasurementUncodedTally.self)
    r.record("symbol", original.symbol)
    r.record("subclassSupports", MeasurementUncodedTally.supportsSecureCoding)
    r.record("requiresSecureCoding", archiver.requiresSecureCoding)
    archiver.finishEncoding()
    r.record("archiveError", archiver.error.map(errorInfo))
}
