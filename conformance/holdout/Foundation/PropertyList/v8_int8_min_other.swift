// SPDX-License-Identifier: Apache-2.0
// V8: a number at an edge (Int8.min as NSNumber) in an array: valid for each format.
import Foundation
import ProbeKit

func probe_Foundation_PropertyList_v8_int8_min_other(_ r: Recorder) {
    let v: Any = [NSNumber(value: Int8.min)] as [Any]
    r.record("openStep", PropertyListSerialization.propertyList(v, isValidFor: .openStep))
    r.record("xml", PropertyListSerialization.propertyList(v, isValidFor: .xml))
    r.record("binary", PropertyListSerialization.propertyList(v, isValidFor: .binary))
}
