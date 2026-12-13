// SPDX-License-Identifier: Apache-2.0
// Secure archive of an NSDictionary subclass with its own init(coder:) and no supportsSecureCoding override.
import Foundation
import ProbeKit

final class MeasurementClusterDictionary: NSDictionary {
    override var count: Int { 0 }
    override func object(forKey aKey: Any) -> Any? { nil }
    override func keyEnumerator() -> NSEnumerator { NSArray().objectEnumerator() }
    override init() { super.init() }
    override init(objects: UnsafePointer<AnyObject>?, forKeys keys: UnsafePointer<any NSCopying>?, count cnt: Int) {
        super.init(objects: objects, forKeys: keys, count: cnt)
    }
    required init?(coder: NSCoder) { super.init() }
}

func probe_Foundation_Measurement_secure_cluster_dictionary_own_coder(_ r: Recorder) {
    r.record("subclassSupports", MeasurementClusterDictionary.supportsSecureCoding)
    do {
        _ = try NSKeyedArchiver.archivedData(withRootObject: MeasurementClusterDictionary(), requiringSecureCoding: true)
        r.record("archived", true)
    } catch {
        let ns = error as NSError
        r.record("error", ["domain": ns.domain, "code": ns.code] as [String: Any])
    }
}
