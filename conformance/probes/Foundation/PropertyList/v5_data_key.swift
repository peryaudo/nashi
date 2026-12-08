// SPDX-License-Identifier: Apache-2.0
// V5: an NSDictionary with a Data key: valid for each format.
import Foundation
import ProbeKit

func probe_Foundation_PropertyList_v5_data_key(_ r: Recorder) {
    let v: Any = NSDictionary(object: "v", forKey: NSData(bytes: [UInt8(1)], length: 1))
    r.record("openStep", PropertyListSerialization.propertyList(v, isValidFor: .openStep))
    r.record("xml", PropertyListSerialization.propertyList(v, isValidFor: .xml))
    r.record("binary", PropertyListSerialization.propertyList(v, isValidFor: .binary))
}
