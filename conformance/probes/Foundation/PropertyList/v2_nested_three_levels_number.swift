// SPDX-License-Identifier: Apache-2.0
// V2: arrays and dictionaries nested three levels deep with a number at the bottom: valid for each format.
import Foundation
import ProbeKit

func probe_Foundation_PropertyList_v2_nested_three_levels_number(_ r: Recorder) {
    let v: Any = [["k": [[1]]]] as [Any]
    r.record("openStep", PropertyListSerialization.propertyList(v, isValidFor: .openStep))
    r.record("xml", PropertyListSerialization.propertyList(v, isValidFor: .xml))
    r.record("binary", PropertyListSerialization.propertyList(v, isValidFor: .binary))
}
