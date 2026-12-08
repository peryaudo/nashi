// SPDX-License-Identifier: Apache-2.0
// V4: an NSObject at depth 2 between valid siblings: valid for each format.
import Foundation
import ProbeKit

func probe_Foundation_PropertyList_v4_nsobject_depth2_other(_ r: Recorder) {
    let v: Any = [["p", NSObject(), "q"]] as [Any]
    r.record("openStep", PropertyListSerialization.propertyList(v, isValidFor: .openStep))
    r.record("xml", PropertyListSerialization.propertyList(v, isValidFor: .xml))
    r.record("binary", PropertyListSerialization.propertyList(v, isValidFor: .binary))
}
