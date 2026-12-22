// SPDX-License-Identifier: Apache-2.0
// U3: true and 1 parsed by JSONSerialization.
import Foundation
import CoreFoundation
import ProbeKit

func probe_CoreFoundation_Basics_boolean_json_parsed(_ r: Recorder) {
    func isBool(_ value: Any) -> Bool {
        CFGetTypeID(value as CFTypeRef) == CFBooleanGetTypeID()
    }
    let text = Data("{\"yes\":true,\"no\":false,\"one\":1,\"zero\":0}".utf8)
    let object = try! JSONSerialization.jsonObject(with: text) as! [String: Any]
    for key in ["yes", "no", "one", "zero"] {
        r.record(key, isBool(object[key]!))
    }
}
