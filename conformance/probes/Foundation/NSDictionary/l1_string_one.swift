// SPDX-License-Identifier: Apache-2.0
// L1: object(forKey:) with the string "1" on a dictionary keyed by NSNumber(value: 1): found and the value.
import Foundation
import ProbeKit

/// An NSString of a Swift string.
private func str(_ s: String) -> NSString { NSString(string: s) }

func probe_Foundation_NSDictionary_l1_string_one(_ r: Recorder) {
    let d = NSDictionary(objects: [str("int")], forKeys: [NSNumber(value: 1)])
    let v = d.object(forKey: "1" as String)
    r.record("found", v != nil)
    r.record("value", v as? String)
}
