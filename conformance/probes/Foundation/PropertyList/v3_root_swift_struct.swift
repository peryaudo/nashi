// SPDX-License-Identifier: Apache-2.0
// V3: a root that is no property-list object (Plain()): valid for each format.
import Foundation
import ProbeKit

private struct Plain { var x = 1 }

func probe_Foundation_PropertyList_v3_root_swift_struct(_ r: Recorder) {
    let v: Any = Plain()
    r.record("openStep", PropertyListSerialization.propertyList(v, isValidFor: .openStep))
    r.record("xml", PropertyListSerialization.propertyList(v, isValidFor: .xml))
    r.record("binary", PropertyListSerialization.propertyList(v, isValidFor: .binary))
}
