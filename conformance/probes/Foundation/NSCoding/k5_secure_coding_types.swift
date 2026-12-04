// SPDX-License-Identifier: Apache-2.0
// K5: the classes [SC] lists tested with `is NSSecureCoding.Type`.
import Foundation
import ProbeKit

func probe_Foundation_NSCoding_k5_secure_coding_types(_ r: Recorder) {
    let classes: [(String, AnyClass)] = [("NSString", NSString.self), ("NSMutableString", NSMutableString.self), ("NSNumber", NSNumber.self), ("NSValue", NSValue.self), ("NSError", NSError.self), ("NSData", NSData.self), ("NSDate", NSDate.self), ("NSURL", NSURL.self), ("NSArray", NSArray.self), ("NSDictionary", NSDictionary.self), ("NSLocale", NSLocale.self), ("NSCalendar", NSCalendar.self), ("NSMeasurement", NSMeasurement.self), ("ISO8601DateFormatter", ISO8601DateFormatter.self)]
    var out: [String: Bool] = [:]
    for (name, cls) in classes { out[name] = cls is NSSecureCoding.Type }
    r.record("is_secure_coding_type", out)
}
