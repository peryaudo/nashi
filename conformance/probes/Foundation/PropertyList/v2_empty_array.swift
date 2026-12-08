// SPDX-License-Identifier: Apache-2.0
// V2: an empty array: valid for each format.
import Foundation
import ProbeKit

func probe_Foundation_PropertyList_v2_empty_array(_ r: Recorder) {
    let v: Any = [Any]()
    r.record("openStep", PropertyListSerialization.propertyList(v, isValidFor: .openStep))
    r.record("xml", PropertyListSerialization.propertyList(v, isValidFor: .xml))
    r.record("binary", PropertyListSerialization.propertyList(v, isValidFor: .binary))
}
