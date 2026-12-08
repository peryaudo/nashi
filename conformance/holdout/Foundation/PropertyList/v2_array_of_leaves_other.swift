// SPDX-License-Identifier: Apache-2.0
// V2: an array of other leaves of the six kinds: valid for each format.
import Foundation
import ProbeKit

func probe_Foundation_PropertyList_v2_array_of_leaves_other(_ r: Recorder) {
    let v: Any = ["t", Data(), -3, 0.25, false, Date(timeIntervalSinceReferenceDate: 5)] as [Any]
    r.record("openStep", PropertyListSerialization.propertyList(v, isValidFor: .openStep))
    r.record("xml", PropertyListSerialization.propertyList(v, isValidFor: .xml))
    r.record("binary", PropertyListSerialization.propertyList(v, isValidFor: .binary))
}
