// SPDX-License-Identifier: Apache-2.0
// V4: NSNull as a dictionary value at depth 2: valid for each format.
import Foundation
import ProbeKit

func probe_Foundation_PropertyList_v4_nsnull_dictionary_depth2_other(_ r: Recorder) {
    let v: Any = ["o": ["i": NSNull()]] as [String: Any]
    r.record("openStep", PropertyListSerialization.propertyList(v, isValidFor: .openStep))
    r.record("xml", PropertyListSerialization.propertyList(v, isValidFor: .xml))
    r.record("binary", PropertyListSerialization.propertyList(v, isValidFor: .binary))
}
