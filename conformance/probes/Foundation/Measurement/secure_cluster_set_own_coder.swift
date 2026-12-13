// SPDX-License-Identifier: Apache-2.0
// Secure archive of an NSSet subclass with its own init(coder:) and no supportsSecureCoding override.
import Foundation
import ProbeKit

final class MeasurementClusterSet: NSSet {
    override var count: Int { 0 }
    override func member(_ object: Any) -> Any? { nil }
    override func objectEnumerator() -> NSEnumerator { NSArray().objectEnumerator() }
    override init() { super.init() }
    override init(objects: UnsafePointer<AnyObject>?, count cnt: Int) { super.init(objects: objects, count: cnt) }
    required init?(coder: NSCoder) { super.init() }
}

func probe_Foundation_Measurement_secure_cluster_set_own_coder(_ r: Recorder) {
    r.record("subclassSupports", MeasurementClusterSet.supportsSecureCoding)
    do {
        _ = try NSKeyedArchiver.archivedData(withRootObject: MeasurementClusterSet(), requiringSecureCoding: true)
        r.record("archived", true)
    } catch {
        let ns = error as NSError
        r.record("error", ["domain": ns.domain, "code": ns.code] as [String: Any])
    }
}
