// SPDX-License-Identifier: Apache-2.0
// V5: a Swift [Int: String]: valid for each format.
import Foundation
import ProbeKit

func probe_Foundation_PropertyList_v5_swift_int_keys(_ r: Recorder) {
    let v: Any = [1: "a", 2: "b"] as [Int: String]
    r.record("openStep", PropertyListSerialization.propertyList(v, isValidFor: .openStep))
    r.record("xml", PropertyListSerialization.propertyList(v, isValidFor: .xml))
    r.record("binary", PropertyListSerialization.propertyList(v, isValidFor: .binary))
}
