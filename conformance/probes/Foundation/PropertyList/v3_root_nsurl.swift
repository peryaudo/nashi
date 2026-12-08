// SPDX-License-Identifier: Apache-2.0
// V3: a root that is no property-list object (NSURL(string: "https://example.com/a")!): valid for each format.
import Foundation
import ProbeKit

func probe_Foundation_PropertyList_v3_root_nsurl(_ r: Recorder) {
    let v: Any = NSURL(string: "https://example.com/a")!
    r.record("openStep", PropertyListSerialization.propertyList(v, isValidFor: .openStep))
    r.record("xml", PropertyListSerialization.propertyList(v, isValidFor: .xml))
    r.record("binary", PropertyListSerialization.propertyList(v, isValidFor: .binary))
}
