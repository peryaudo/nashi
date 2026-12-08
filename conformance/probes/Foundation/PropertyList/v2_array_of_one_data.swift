// SPDX-License-Identifier: Apache-2.0
// V2: an array of one data alone: valid for each format (openStep tells which leaf kinds it takes).
import Foundation
import ProbeKit

func probe_Foundation_PropertyList_v2_array_of_one_data(_ r: Recorder) {
    let v: Any = [Data([1])] as [Any]
    r.record("openStep", PropertyListSerialization.propertyList(v, isValidFor: .openStep))
    r.record("xml", PropertyListSerialization.propertyList(v, isValidFor: .xml))
    r.record("binary", PropertyListSerialization.propertyList(v, isValidFor: .binary))
}
