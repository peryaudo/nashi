// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

final class MeasurementPlainRod: UnitLength, @unchecked Sendable {}

/// An error as its domain and code only.
private func errorInfo(_ error: any Error) -> [String: Any] {
    let ns = error as NSError
    return ["domain": ns.domain, "code": ns.code]
}

func probe_Foundation_Measurement_unit_secure_named_dimension_unsecured(_ r: Recorder) {
    let original = MeasurementPlainRod(symbol: "rod", converter: UnitConverterLinear(coefficient: 5.0292))
    let archiver = NSKeyedArchiver(requiringSecureCoding: false)
    archiver.setClassName("probe.unit_secure_named_dimension_unsecured.Unit", for: MeasurementPlainRod.self)
    archiver.encode(original, forKey: NSKeyedArchiveRootObjectKey)
    archiver.finishEncoding()
    r.record("archiveError", archiver.error.map(errorInfo))
    do {
        let unarchiver = try NSKeyedUnarchiver(forReadingFrom: archiver.encodedData)
        unarchiver.requiresSecureCoding = false
        unarchiver.setClass(MeasurementPlainRod.self, forClassName: "probe.unit_secure_named_dimension_unsecured.Unit")
        let read = unarchiver.decodeObject(forKey: NSKeyedArchiveRootObjectKey) as? Unit
        r.record("readError", unarchiver.error.map(errorInfo))
        r.record("read", read != nil)
        r.record("symbol", read?.symbol)
        r.record("isSubclass", read.map { type(of: $0) == MeasurementPlainRod.self })
        unarchiver.finishDecoding()
    } catch {
        r.record("openError", errorInfo(error))
    }
}
