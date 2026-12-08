// SPDX-License-Identifier: Apache-2.0
// V2: an array of the six leaf kinds: valid for each format.
import Foundation
import ProbeKit

func probe_Foundation_PropertyList_v2_array_of_leaves(_ r: Recorder) {
    let v: Any = ["s", Data([1]), 1, 1.5, true, Date(timeIntervalSinceReferenceDate: 0)] as [Any]
    r.record("openStep", PropertyListSerialization.propertyList(v, isValidFor: .openStep))
    r.record("xml", PropertyListSerialization.propertyList(v, isValidFor: .xml))
    r.record("binary", PropertyListSerialization.propertyList(v, isValidFor: .binary))
}
