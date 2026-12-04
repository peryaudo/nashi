// SPDX-License-Identifier: Apache-2.0
// L1: object(forKey:) with NSNumber(value: 1.0) on a dictionary keyed by NSNumber(value: 1): found and the value.
import Foundation
import ProbeKit

/// An NSString of a Swift string.
private func str(_ s: String) -> NSString { NSString(string: s) }

func probe_Foundation_NSDictionary_l1_nsnumber_double(_ r: Recorder) {
    let d = NSDictionary(objects: [str("int")], forKeys: [NSNumber(value: 1)])
    let v = d.object(forKey: NSNumber(value: 1.0))
    r.record("found", v != nil)
    r.record("value", v as? String)
}
