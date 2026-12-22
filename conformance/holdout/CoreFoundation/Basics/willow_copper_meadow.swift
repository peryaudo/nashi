// SPDX-License-Identifier: Apache-2.0
// Booleans and numbers parsed from a JSON array.
import Foundation
import CoreFoundation
import ProbeKit

func probe_CoreFoundation_Basics_willow_copper_meadow(_ r: Recorder) {
    func isBool(_ value: Any) -> Bool {
        CFGetTypeID(value as CFTypeRef) == CFBooleanGetTypeID()
    }
    let text = Data("[0.0,false,2,true,1e0,-1]".utf8)
    let items = try! JSONSerialization.jsonObject(with: text) as! [Any]
    r.record("kinds", items.map { isBool($0) })
}
