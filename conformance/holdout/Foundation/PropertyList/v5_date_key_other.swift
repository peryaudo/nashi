// SPDX-License-Identifier: Apache-2.0
// V5: an NSDictionary with a date key: valid for each format.
import Foundation
import ProbeKit

func probe_Foundation_PropertyList_v5_date_key_other(_ r: Recorder) {
    let v: Any = NSDictionary(object: "v", forKey: NSDate(timeIntervalSinceReferenceDate: 0))
    r.record("openStep", PropertyListSerialization.propertyList(v, isValidFor: .openStep))
    r.record("xml", PropertyListSerialization.propertyList(v, isValidFor: .xml))
    r.record("binary", PropertyListSerialization.propertyList(v, isValidFor: .binary))
}
