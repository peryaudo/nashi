// SPDX-License-Identifier: Apache-2.0
// V9: checking a mutable dictionary for each format leaves its count and entries as they were.
import Foundation
import ProbeKit

func probe_Foundation_PropertyList_v9_argument_unchanged_other(_ r: Recorder) {
    let d = NSMutableDictionary(dictionary: ["p": "q", "n": 2])
    _ = PropertyListSerialization.propertyList(d, isValidFor: .openStep)
    _ = PropertyListSerialization.propertyList(d, isValidFor: .xml)
    _ = PropertyListSerialization.propertyList(d, isValidFor: .binary)
    r.record("count", d.count)
    r.record("p", d.object(forKey: "p") as? String)
    r.record("n", (d.object(forKey: "n") as? NSNumber)?.intValue)
}
