// SPDX-License-Identifier: Apache-2.0
// M8: an immutable dictionary from init(objects:forKeys:) cast with as AnyObject as? NSMutableDictionary: whether the cast succeeds.
import Foundation
import ProbeKit

/// An NSNumber of an integer.
private func num(_ v: Int) -> NSNumber { NSNumber(value: v) }

/// An NSString of a Swift string.
private func str(_ s: String) -> NSString { NSString(string: s) }

func probe_Foundation_NSDictionary_m8_cast_objects_forKeys(_ r: Recorder) {
    let d: NSDictionary = NSDictionary(objects: [num(1)], forKeys: [str("a")])
    r.record("cast_succeeds", (d as AnyObject as? NSMutableDictionary) != nil)
}
