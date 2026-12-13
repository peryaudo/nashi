// SPDX-License-Identifier: Apache-2.0
// Secure archive of an NSData subclass with its own init(coder:) and inherited
// supportsSecureCoding that names itself as classForCoder.
import Foundation
import ProbeKit

final class MeasurementKeptData: NSData {
    nonisolated(unsafe) static let storage = UnsafeRawPointer(UnsafeMutableRawPointer.allocate(byteCount: 1, alignment: 1))
    override var length: Int { 0 }
    override var bytes: UnsafeRawPointer { MeasurementKeptData.storage }
    override init() { super.init() }
    required init?(coder: NSCoder) { super.init() }
    override var classForCoder: AnyClass { MeasurementKeptData.self }
}

func probe_Foundation_Measurement_secure_kept_class_cluster(_ r: Recorder) {
    let data = MeasurementKeptData()
    let archiverClass: AnyClass? = data.classForKeyedArchiver
    r.record("archiverClassIsOwn", archiverClass.map { ObjectIdentifier($0) == ObjectIdentifier(MeasurementKeptData.self) } ?? false)
    r.record("subclassSupports", MeasurementKeptData.supportsSecureCoding)
    do {
        _ = try NSKeyedArchiver.archivedData(withRootObject: data, requiringSecureCoding: true)
        r.record("archived", true)
    } catch {
        let ns = error as NSError
        r.record("error", ["domain": ns.domain, "code": ns.code] as [String: Any])
    }
}
