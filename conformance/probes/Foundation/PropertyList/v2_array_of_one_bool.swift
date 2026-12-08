// SPDX-License-Identifier: Apache-2.0
// V2: an array of one bool alone: valid for each format (openStep tells which leaf kinds it takes).
import Foundation
import ProbeKit

func probe_Foundation_PropertyList_v2_array_of_one_bool(_ r: Recorder) {
    let v: Any = [true] as [Any]
    r.record("openStep", PropertyListSerialization.propertyList(v, isValidFor: .openStep))
    r.record("xml", PropertyListSerialization.propertyList(v, isValidFor: .xml))
    r.record("binary", PropertyListSerialization.propertyList(v, isValidFor: .binary))
}
