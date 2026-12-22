// SPDX-License-Identifier: Apache-2.0
// U14: which of the value and collection kinds share an identifier.
import Foundation
import CoreFoundation
import ProbeKit

func probe_CoreFoundation_Basics_type_id_value_kinds(_ r: Recorder) {
    let values: [(String, Any)] = [
        ("object", NSObject()),
        ("string", NSString(string: "a")),
        ("number", NSNumber(value: 2)),
        ("boolean", NSNumber(value: true)),
        ("data", NSData(data: Data([1]))),
        ("array", NSArray(array: [1])),
        ("array_other", NSArray()),
        ("dictionary", NSDictionary(dictionary: ["a": 1])),
        ("dictionary_other", NSDictionary()),
        ("set", NSSet(array: [1])),
        ("url", NSURL(string: "https://example.com/a")!),
        ("url_other", NSURL(string: "b")!),
        ("attributed", NSAttributedString(string: "a")),
        ("null", NSNull()),
        ("date", NSDate(timeIntervalSinceReferenceDate: 1)),
    ]
    // For each name, the first name in the list whose identifier it shares.
    let ids = values.map { CFGetTypeID($0.1 as CFTypeRef) }
    for (index, value) in values.enumerated() {
        r.record(value.0, values[ids.firstIndex(of: ids[index])!].0)
    }
}
