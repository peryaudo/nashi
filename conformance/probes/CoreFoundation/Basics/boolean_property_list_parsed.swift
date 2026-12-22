// SPDX-License-Identifier: Apache-2.0
// A Boolean and an integer read back from a binary property list.
import Foundation
import CoreFoundation
import ProbeKit

func probe_CoreFoundation_Basics_boolean_property_list_parsed(_ r: Recorder) {
    func isBool(_ value: Any) -> Bool {
        CFGetTypeID(value as CFTypeRef) == CFBooleanGetTypeID()
    }
    let source: [String: Any] = ["yes": true, "one": 1]
    let encoded = try! PropertyListSerialization.data(fromPropertyList: source, format: .binary, options: 0)
    let decoded = try! PropertyListSerialization.propertyList(from: encoded, options: [], format: nil) as! [String: Any]
    r.record("yes", isBool(decoded["yes"]!))
    r.record("one", isBool(decoded["one"]!))
}
