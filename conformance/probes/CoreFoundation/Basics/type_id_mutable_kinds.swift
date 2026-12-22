// SPDX-License-Identifier: Apache-2.0
// U15: whether a mutable object shares the identifier of its immutable kind.
import Foundation
import CoreFoundation
import ProbeKit

func probe_CoreFoundation_Basics_type_id_mutable_kinds(_ r: Recorder) {
    let values: [(String, Any)] = [
        ("string", NSString(string: "a")),
        ("mutable_string", NSMutableString(string: "a")),
        ("data", NSData()),
        ("mutable_data", NSMutableData()),
        ("array", NSArray(array: [1])),
        ("mutable_array", NSMutableArray(array: [1])),
        ("dictionary", NSDictionary(dictionary: ["a": 1])),
        ("mutable_dictionary", NSMutableDictionary(dictionary: ["a": 1])),
        ("set", NSSet(array: [1])),
        ("mutable_set", NSMutableSet(array: [1])),
        ("attributed", NSAttributedString(string: "a")),
        ("mutable_attributed", NSMutableAttributedString(string: "a")),
    ]
    // For each name, the first name in the list whose identifier it shares.
    let ids = values.map { CFGetTypeID($0.1 as CFTypeRef) }
    for (index, value) in values.enumerated() {
        r.record(value.0, values[ids.firstIndex(of: ids[index])!].0)
    }
}
