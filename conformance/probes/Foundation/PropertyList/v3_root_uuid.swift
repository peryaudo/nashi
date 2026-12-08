// SPDX-License-Identifier: Apache-2.0
// V3: a root that is no property-list object (UUID(uuidString: "E621E1F8-C36C-495A-93FC-0C247A3E6E5F")!): valid for each format.
import Foundation
import ProbeKit

func probe_Foundation_PropertyList_v3_root_uuid(_ r: Recorder) {
    let v: Any = UUID(uuidString: "E621E1F8-C36C-495A-93FC-0C247A3E6E5F")!
    r.record("openStep", PropertyListSerialization.propertyList(v, isValidFor: .openStep))
    r.record("xml", PropertyListSerialization.propertyList(v, isValidFor: .xml))
    r.record("binary", PropertyListSerialization.propertyList(v, isValidFor: .binary))
}
