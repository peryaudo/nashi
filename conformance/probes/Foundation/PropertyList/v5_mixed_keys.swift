// SPDX-License-Identifier: Apache-2.0
// V5: an NSDictionary with one string key and one number key: valid for each format.
import Foundation
import ProbeKit

func probe_Foundation_PropertyList_v5_mixed_keys(_ r: Recorder) {
    let v: Any = NSDictionary(objects: ["v", "w"], forKeys: [NSString(string: "k"), NSNumber(value: 2)])
    r.record("openStep", PropertyListSerialization.propertyList(v, isValidFor: .openStep))
    r.record("xml", PropertyListSerialization.propertyList(v, isValidFor: .xml))
    r.record("binary", PropertyListSerialization.propertyList(v, isValidFor: .binary))
}
