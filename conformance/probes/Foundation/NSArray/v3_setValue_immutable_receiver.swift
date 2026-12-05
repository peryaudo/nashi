// SPDX-License-Identifier: Apache-2.0
// V3: setValue(5, forKey: "k") on an immutable NSArray holding two mutable dictionaries.
import Foundation
import ProbeKit

/// A number as an integer, or nil when the object is not an NSNumber.
private func int(_ x: Any?) -> Int? { (x as? NSNumber)?.intValue }

func probe_Foundation_NSArray_v3_setValue_immutable_receiver(_ r: Recorder) {
    let d1 = NSMutableDictionary()
    let d2 = NSMutableDictionary()
    let a = NSArray(array: [d1, d2])
    a.setValue(5, forKey: "k")
    r.record("after_set", [int(d1.object(forKey: "k")), int(d2.object(forKey: "k"))])
    r.record("count", a.count)
    a.setValue(nil, forKey: "k")
    r.record("still_has_key", [d1.object(forKey: "k") != nil, d2.object(forKey: "k") != nil])
}
