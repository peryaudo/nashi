// SPDX-License-Identifier: Apache-2.0
// U3: a Bool and an Int read back from an NSDictionary.
import Foundation
import CoreFoundation
import ProbeKit

func probe_CoreFoundation_Basics_boolean_after_nsdictionary(_ r: Recorder) {
    func isBool(_ value: Any) -> Bool {
        CFGetTypeID(value as CFTypeRef) == CFBooleanGetTypeID()
    }
    let values: [String: Any] = ["flag": true, "off": false, "count": 1]
    let dictionary = values as NSDictionary
    r.record("flag", isBool(dictionary["flag"]!))
    r.record("off", isBool(dictionary["off"]!))
    r.record("count", isBool(dictionary["count"]!))
}
