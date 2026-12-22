// SPDX-License-Identifier: Apache-2.0
// Identifiers of other collection and string instances, mutable and not.
import Foundation
import CoreFoundation
import ProbeKit

func probe_CoreFoundation_Basics_harbor_pebble_cartographer(_ r: Recorder) {
    let values: [(String, Any)] = [
        ("list", NSMutableArray()),
        ("table", NSMutableDictionary()),
        ("text", NSMutableString()),
        ("fixed_list", NSArray(array: ["q", "r"])),
        ("fixed_table", NSDictionary(dictionary: ["k": "v", "m": "n"])),
        ("fixed_text", NSString(string: "a much longer string kept out of line")),
        ("group", NSSet()),
        ("address", NSURL(string: "custom:thing")!),
    ]
    // For each name, the first name in the list whose identifier it shares.
    let ids = values.map { CFGetTypeID($0.1 as CFTypeRef) }
    for (index, value) in values.enumerated() {
        r.record(value.0, values[ids.firstIndex(of: ids[index])!].0)
    }
}
