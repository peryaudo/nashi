// SPDX-License-Identifier: Apache-2.0
// Secure archive of an NSString subclass with its own init(coder:) and no supportsSecureCoding override.
import Foundation
import ProbeKit

final class MeasurementClusterString: NSString {
    override var length: Int { 1 }
    override func character(at index: Int) -> unichar { 97 }
    override init() { super.init() }
    required init?(coder: NSCoder) { super.init() }
}

func probe_Foundation_Measurement_secure_cluster_string_own_coder(_ r: Recorder) {
    r.record("subclassSupports", MeasurementClusterString.supportsSecureCoding)
    do {
        _ = try NSKeyedArchiver.archivedData(withRootObject: MeasurementClusterString(), requiringSecureCoding: true)
        r.record("archived", true)
    } catch {
        let ns = error as NSError
        r.record("error", ["domain": ns.domain, "code": ns.code] as [String: Any])
    }
}
