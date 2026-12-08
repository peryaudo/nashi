// SPDX-License-Identifier: Apache-2.0
// V6: an NSMutableArray added to itself: valid for each format (may end the process).
import Foundation
import ProbeKit

func probe_Foundation_PropertyList_v6_array_contains_itself(_ r: Recorder) {
    let a = NSMutableArray()
    a.add("x")
    a.add(a)
    let v: Any = a
    r.record("openStep", PropertyListSerialization.propertyList(v, isValidFor: .openStep))
    r.record("xml", PropertyListSerialization.propertyList(v, isValidFor: .xml))
    r.record("binary", PropertyListSerialization.propertyList(v, isValidFor: .binary))
    a.removeAllObjects()
}
