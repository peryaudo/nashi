// SPDX-License-Identifier: Apache-2.0
// E6: large integral Doubles of either sign around the signed 64-bit range.
import Foundation
import ProbeKit

func probe_Foundation_NSRegularExpression_h_error_boundary_value(_ r: Recorder) {
    let values: [(String, Any)] = [
        ("native_inside", 5e18),
        ("boxed_outside", NSNumber(value: 2e19)),
        ("native_negative_inside", -1e18),
        ("boxed_negative_outside", NSNumber(value: -1e19)),
    ]
    for (name, value) in values {
        let e = NSError(
            domain: NSCocoaErrorDomain, code: 2048,
            userInfo: ["NSInvalidValue": value])
        r.record("\(name)_localized", e.localizedDescription)
        r.record("\(name)_description", e.description)
    }
}
