// SPDX-License-Identifier: Apache-2.0
// V3: a root that is no property-list object (Optional<Int>.none as Any): valid for each format.
import Foundation
import ProbeKit

func probe_Foundation_PropertyList_v3_root_optional_none(_ r: Recorder) {
    let v: Any = Optional<Int>.none as Any
    r.record("openStep", PropertyListSerialization.propertyList(v, isValidFor: .openStep))
    r.record("xml", PropertyListSerialization.propertyList(v, isValidFor: .xml))
    r.record("binary", PropertyListSerialization.propertyList(v, isValidFor: .binary))
}
