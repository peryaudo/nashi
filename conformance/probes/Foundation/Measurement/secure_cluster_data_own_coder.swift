// SPDX-License-Identifier: Apache-2.0
// Secure archive of an NSData subclass with its own init(coder:) and no supportsSecureCoding override.
import Foundation
import ProbeKit

final class MeasurementClusterData: NSData {
    nonisolated(unsafe) static let storage = UnsafeRawPointer(UnsafeMutableRawPointer.allocate(byteCount: 1, alignment: 1))
    override var length: Int { 0 }
    override var bytes: UnsafeRawPointer { MeasurementClusterData.storage }
    override init() { super.init() }
    required init?(coder: NSCoder) { super.init() }
}

func probe_Foundation_Measurement_secure_cluster_data_own_coder(_ r: Recorder) {
    r.record("subclassSupports", MeasurementClusterData.supportsSecureCoding)
    do {
        _ = try NSKeyedArchiver.archivedData(withRootObject: MeasurementClusterData(), requiringSecureCoding: true)
        r.record("archived", true)
    } catch {
        let ns = error as NSError
        r.record("error", ["domain": ns.domain, "code": ns.code] as [String: Any])
    }
}
