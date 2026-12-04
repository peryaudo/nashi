// SPDX-License-Identifier: Apache-2.0
// B7: an NSDictionary keyed by NSNumber(value: 1) cast as! [AnyHashable: Any], looked up with AnyHashable(Int8(1)): found or not.
import Foundation
import ProbeKit

/// An NSString of a Swift string.
private func str(_ s: String) -> NSString { NSString(string: s) }

func probe_Foundation_NSDictionary_b7_anyhashable_int8(_ r: Recorder) {
    let d = NSDictionary(objects: [str("v")], forKeys: [NSNumber(value: 1)])
    let swift = d as! [AnyHashable: Any]
    r.record("found", swift[AnyHashable(Int8(1))] != nil)
}
