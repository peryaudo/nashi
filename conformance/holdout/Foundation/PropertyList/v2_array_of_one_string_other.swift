// SPDX-License-Identifier: Apache-2.0
// V2: an array of one string with spaces: valid for each format.
import Foundation
import ProbeKit

func probe_Foundation_PropertyList_v2_array_of_one_string_other(_ r: Recorder) {
    let v: Any = ["a b c"] as [Any]
    r.record("openStep", PropertyListSerialization.propertyList(v, isValidFor: .openStep))
    r.record("xml", PropertyListSerialization.propertyList(v, isValidFor: .xml))
    r.record("binary", PropertyListSerialization.propertyList(v, isValidFor: .binary))
}
