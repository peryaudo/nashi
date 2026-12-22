// SPDX-License-Identifier: Apache-2.0
// U3: a Bool and an Int read back from a CFDictionary.
import Foundation
import CoreFoundation
import CoreGraphics
import ProbeKit

func probe_CoreFoundation_Basics_boolean_after_cfdictionary(_ r: Recorder) {
    func isBool(_ value: Any) -> Bool {
        CFGetTypeID(value as CFTypeRef) == CFBooleanGetTypeID()
    }
    let values: [String: Any] = ["flag": true, "off": false, "count": 0]
    let dictionary = values as CFDictionary
    let read = dictionary as NSDictionary
    r.record("flag", isBool(read["flag"]!))
    r.record("off", isBool(read["off"]!))
    r.record("count", isBool(read["count"]!))
    let swift = read as! [String: Any]
    r.record("flag_in_swift_dictionary", isBool(swift["flag"]!))
    r.record("count_in_swift_dictionary", isBool(swift["count"]!))
}
