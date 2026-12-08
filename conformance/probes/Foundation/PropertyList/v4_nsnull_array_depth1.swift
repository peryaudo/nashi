// SPDX-License-Identifier: Apache-2.0
// V4: NSNull() as an array element at depth 1: valid for each format.
import Foundation
import ProbeKit

func probe_Foundation_PropertyList_v4_nsnull_array_depth1(_ r: Recorder) {
    let v: Any = ["a", NSNull(), "b"] as [Any]
    r.record("openStep", PropertyListSerialization.propertyList(v, isValidFor: .openStep))
    r.record("xml", PropertyListSerialization.propertyList(v, isValidFor: .xml))
    r.record("binary", PropertyListSerialization.propertyList(v, isValidFor: .binary))
}
