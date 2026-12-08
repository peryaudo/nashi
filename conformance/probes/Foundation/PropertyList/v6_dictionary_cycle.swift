// SPDX-License-Identifier: Apache-2.0
// V6: an NSMutableDictionary holding an array that holds the dictionary: valid for each format (may end the process).
import Foundation
import ProbeKit

func probe_Foundation_PropertyList_v6_dictionary_cycle(_ r: Recorder) {
    let d = NSMutableDictionary()
    let a = NSMutableArray()
    a.add(d)
    d.setObject(a, forKey: "a" as NSString)
    let v: Any = d
    r.record("openStep", PropertyListSerialization.propertyList(v, isValidFor: .openStep))
    r.record("xml", PropertyListSerialization.propertyList(v, isValidFor: .xml))
    r.record("binary", PropertyListSerialization.propertyList(v, isValidFor: .binary))
    a.removeAllObjects()
}
