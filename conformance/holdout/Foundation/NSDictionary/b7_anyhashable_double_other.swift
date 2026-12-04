// SPDX-License-Identifier: Apache-2.0
// B7: an NSDictionary keyed by NSNumber(value: 3) cast as! [AnyHashable: Any], looked up with AnyHashable(3.0) on the key 3: found or not.
import Foundation
import ProbeKit

/// An NSString of a Swift string.
private func str(_ s: String) -> NSString { NSString(string: s) }

func probe_Foundation_NSDictionary_b7_anyhashable_double_other(_ r: Recorder) {
    let d = NSDictionary(objects: [str("v")], forKeys: [NSNumber(value: 3)])
    let swift = d as! [AnyHashable: Any]
    r.record("found", swift[AnyHashable(3.0)] != nil)
}
