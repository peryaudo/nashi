// SPDX-License-Identifier: Apache-2.0
// V3: a root that is no property-list object (Own()): valid for each format.
import Foundation
import ProbeKit

private final class Own: NSObject {}

func probe_Foundation_PropertyList_v3_root_own_object(_ r: Recorder) {
    let v: Any = Own()
    r.record("openStep", PropertyListSerialization.propertyList(v, isValidFor: .openStep))
    r.record("xml", PropertyListSerialization.propertyList(v, isValidFor: .xml))
    r.record("binary", PropertyListSerialization.propertyList(v, isValidFor: .binary))
}
