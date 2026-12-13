// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

final class MeasurementNamedCubit: UnitLength, @unchecked Sendable {
    override class var supportsSecureCoding: Bool { true }
}

/// An error as its domain and code only.
private func errorInfo(_ error: any Error) -> [String: Any] {
    let ns = error as NSError
    return ["domain": ns.domain, "code": ns.code]
}

func probe_Foundation_Measurement_unit_secure_named_dimension_read(_ r: Recorder) {
    let original = MeasurementNamedCubit(symbol: "cubit", converter: UnitConverterLinear(coefficient: 0.4572))
    let archiver = NSKeyedArchiver(requiringSecureCoding: true)
    archiver.setClassName("probe.unit_secure_named_dimension_read.Unit", for: MeasurementNamedCubit.self)
    archiver.encode(original, forKey: NSKeyedArchiveRootObjectKey)
    archiver.finishEncoding()
    r.record("archiveError", archiver.error.map(errorInfo))
    do {
        let unarchiver = try NSKeyedUnarchiver(forReadingFrom: archiver.encodedData)
        unarchiver.setClass(MeasurementNamedCubit.self, forClassName: "probe.unit_secure_named_dimension_read.Unit")
        let read = unarchiver.decodeObject(of: [MeasurementNamedCubit.self, UnitConverterLinear.self] as [AnyClass], forKey: NSKeyedArchiveRootObjectKey) as? Unit
        r.record("readError", unarchiver.error.map(errorInfo))
        r.record("read", read != nil)
        r.record("symbol", read?.symbol)
        r.record("isSubclass", read.map { type(of: $0) == MeasurementNamedCubit.self })
        r.record("isSuperclass", read.map { type(of: $0) == UnitLength.self })
        unarchiver.finishDecoding()
    } catch {
        r.record("openError", errorInfo(error))
    }
}
