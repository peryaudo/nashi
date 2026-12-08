// SPDX-License-Identifier: Apache-2.0
// V8: a number at an edge (Double.nan) in an array: valid for each format.
import Foundation
import ProbeKit

func probe_Foundation_PropertyList_v8_nan(_ r: Recorder) {
    let v: Any = [Double.nan] as [Any]
    r.record("openStep", PropertyListSerialization.propertyList(v, isValidFor: .openStep))
    r.record("xml", PropertyListSerialization.propertyList(v, isValidFor: .xml))
    r.record("binary", PropertyListSerialization.propertyList(v, isValidFor: .binary))
}
