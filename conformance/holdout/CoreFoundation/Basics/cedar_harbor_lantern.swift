// SPDX-License-Identifier: Apache-2.0
// Boolean and number entries of a mixed dictionary.
import Foundation
import CoreFoundation
import ProbeKit

func probe_CoreFoundation_Basics_cedar_harbor_lantern(_ r: Recorder) {
    func isBool(_ value: Any) -> Bool {
        CFGetTypeID(value as CFTypeRef) == CFBooleanGetTypeID()
    }
    let values: [String: Any] = ["a": false, "b": Int64(0), "c": Float(0), "d": UInt16(1), "e": true]
    let dictionary = values as NSDictionary
    for key in ["a", "b", "c", "d", "e"] {
        r.record(key, isBool(dictionary[key]!))
    }
}
