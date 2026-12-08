// SPDX-License-Identifier: Apache-2.0
// V9: checking a mutable array for each format leaves its count and elements as they were.
import Foundation
import ProbeKit

func probe_Foundation_PropertyList_v9_argument_unchanged(_ r: Recorder) {
    let a = NSMutableArray(array: ["a", 1, ["k": "v"]])
    _ = PropertyListSerialization.propertyList(a, isValidFor: .openStep)
    _ = PropertyListSerialization.propertyList(a, isValidFor: .xml)
    _ = PropertyListSerialization.propertyList(a, isValidFor: .binary)
    r.record("count", a.count)
    r.record("first", a.object(at: 0) as? String)
    r.record("second", (a.object(at: 1) as? NSNumber)?.intValue)
    r.record("third_value", (a.object(at: 2) as? NSDictionary)?.object(forKey: "k") as? String)
}
