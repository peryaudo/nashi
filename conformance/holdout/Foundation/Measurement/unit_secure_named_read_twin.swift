// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

final class MeasurementNamedSack: UnitMass, @unchecked Sendable {
    override class var supportsSecureCoding: Bool { true }
}

/// An error as its domain and code only.
private func errorInfo(_ error: any Error) -> [String: Any] {
    let ns = error as NSError
    return ["domain": ns.domain, "code": ns.code]
}

func probe_Foundation_Measurement_unit_secure_named_read_twin(_ r: Recorder) {
    let original = MeasurementNamedSack(symbol: "sack", converter: UnitConverterLinear(coefficient: 45.36))
    let archiver = NSKeyedArchiver(requiringSecureCoding: true)
    archiver.setClassName("probe.unit_secure_named_read_twin.Unit", for: MeasurementNamedSack.self)
    archiver.encode(original, forKey: NSKeyedArchiveRootObjectKey)
    archiver.finishEncoding()
    r.record("archiveError", archiver.error.map(errorInfo))
    do {
        let unarchiver = try NSKeyedUnarchiver(forReadingFrom: archiver.encodedData)
        unarchiver.setClass(MeasurementNamedSack.self, forClassName: "probe.unit_secure_named_read_twin.Unit")
        let read = unarchiver.decodeObject(of: [UnitMass.self, UnitConverterLinear.self] as [AnyClass], forKey: NSKeyedArchiveRootObjectKey) as? Unit
        r.record("readError", unarchiver.error.map(errorInfo))
        r.record("read", read != nil)
        r.record("symbol", read?.symbol)
        r.record("isSubclass", read.map { type(of: $0) == MeasurementNamedSack.self })
        r.record("isSuperclass", read.map { type(of: $0) == UnitMass.self })
        unarchiver.finishDecoding()
    } catch {
        r.record("openError", errorInfo(error))
    }
}
