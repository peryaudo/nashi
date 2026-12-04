// SPDX-License-Identifier: Apache-2.0
// L1: object(forKey:) with the Swift value false on the key 0 on a dictionary keyed by NSNumber(value: 0): found and the value.
import Foundation
import ProbeKit

/// An NSString of a Swift string.
private func str(_ s: String) -> NSString { NSString(string: s) }

func probe_Foundation_NSDictionary_l1_swift_bool_other(_ r: Recorder) {
    let d = NSDictionary(objects: [str("int")], forKeys: [NSNumber(value: 0)])
    let v = d.object(forKey: false as Bool)
    r.record("found", v != nil)
    r.record("value", v as? String)
}
