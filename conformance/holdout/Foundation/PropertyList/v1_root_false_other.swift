// SPDX-License-Identifier: Apache-2.0
// V1: a root that is no container (false): valid for each format.
import Foundation
import ProbeKit

func probe_Foundation_PropertyList_v1_root_false_other(_ r: Recorder) {
    let v: Any = false
    r.record("openStep", PropertyListSerialization.propertyList(v, isValidFor: .openStep))
    r.record("xml", PropertyListSerialization.propertyList(v, isValidFor: .xml))
    r.record("binary", PropertyListSerialization.propertyList(v, isValidFor: .binary))
}
