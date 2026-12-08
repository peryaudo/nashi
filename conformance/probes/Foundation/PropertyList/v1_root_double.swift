// SPDX-License-Identifier: Apache-2.0
// V1: a root that is no container (1.5): valid for each format.
import Foundation
import ProbeKit

func probe_Foundation_PropertyList_v1_root_double(_ r: Recorder) {
    let v: Any = 1.5
    r.record("openStep", PropertyListSerialization.propertyList(v, isValidFor: .openStep))
    r.record("xml", PropertyListSerialization.propertyList(v, isValidFor: .xml))
    r.record("binary", PropertyListSerialization.propertyList(v, isValidFor: .binary))
}
