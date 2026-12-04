// SPDX-License-Identifier: Apache-2.0
// K5: supportsSecureCoding of each class [SC] lists, read through the cast to NSSecureCoding.Type
// (nil where the cast fails).
import Foundation
import ProbeKit

func probe_Foundation_NSCoding_k5_supports_secure_coding(_ r: Recorder) {
    let classes: [(String, AnyClass)] = [("NSString", NSString.self), ("NSMutableString", NSMutableString.self), ("NSNumber", NSNumber.self), ("NSValue", NSValue.self), ("NSError", NSError.self), ("NSData", NSData.self), ("NSDate", NSDate.self), ("NSURL", NSURL.self), ("NSArray", NSArray.self), ("NSDictionary", NSDictionary.self), ("NSLocale", NSLocale.self), ("NSCalendar", NSCalendar.self), ("NSMeasurement", NSMeasurement.self), ("ISO8601DateFormatter", ISO8601DateFormatter.self)]
    var out: [String: Any] = [:]
    for (name, cls) in classes { out[name] = ((cls as? NSSecureCoding.Type)?.supportsSecureCoding) as Any }
    r.record("supports_secure_coding", out)
}
