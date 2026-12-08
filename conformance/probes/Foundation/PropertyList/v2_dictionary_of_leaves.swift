// SPDX-License-Identifier: Apache-2.0
// V2: a string-keyed dictionary of the six leaf kinds: valid for each format.
import Foundation
import ProbeKit

func probe_Foundation_PropertyList_v2_dictionary_of_leaves(_ r: Recorder) {
    let v: Any = ["s": "s", "d": Data([1]), "i": 1, "r": 1.5, "b": true, "t": Date(timeIntervalSinceReferenceDate: 0)] as [String: Any]
    r.record("openStep", PropertyListSerialization.propertyList(v, isValidFor: .openStep))
    r.record("xml", PropertyListSerialization.propertyList(v, isValidFor: .xml))
    r.record("binary", PropertyListSerialization.propertyList(v, isValidFor: .binary))
}
