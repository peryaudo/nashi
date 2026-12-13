// SPDX-License-Identifier: Apache-2.0
// Secure archive of an NSDictionary subclass with its own init(coder:) and no supportsSecureCoding override.
import Foundation
import ProbeKit

final class MeasurementClusterTwin: NSDictionary {
    override var count: Int { 1 }
    override func object(forKey aKey: Any) -> Any? { (aKey as? String) == "k" ? "v" : nil }
    override func keyEnumerator() -> NSEnumerator { (["k"] as NSArray).objectEnumerator() }
    override init() { super.init() }
    override init(objects: UnsafePointer<AnyObject>?, forKeys keys: UnsafePointer<any NSCopying>?, count cnt: Int) {
        super.init(objects: objects, forKeys: keys, count: cnt)
    }
    required init?(coder: NSCoder) { super.init() }
}

func probe_Foundation_Measurement_secure_cluster_twin(_ r: Recorder) {
    r.record("subclassSupports", MeasurementClusterTwin.supportsSecureCoding)
    do {
        _ = try NSKeyedArchiver.archivedData(withRootObject: MeasurementClusterTwin(), requiringSecureCoding: true)
        r.record("archived", true)
    } catch {
        let ns = error as NSError
        r.record("error", ["domain": ns.domain, "code": ns.code] as [String: Any])
    }
}
