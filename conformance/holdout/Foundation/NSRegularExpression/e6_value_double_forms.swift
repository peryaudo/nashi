// SPDX-License-Identifier: Apache-2.0
// E6: integral, large and small floating values.
import Foundation
import ProbeKit

func probe_Foundation_NSRegularExpression_e6_value_double_forms(_ r: Recorder) {
    let values: [(String, Any)] = [
        ("native_integral", -37.0),
        ("boxed_integral", NSNumber(value: -37.0)),
        ("native_large", 3.0e18),
        ("boxed_large", NSNumber(value: 3.0e18)),
        ("native_small", 2.5e-9),
        ("boxed_small", NSNumber(value: 2.5e-9)),
    ]
    for (name, value) in values {
        let e = NSError(
            domain: NSCocoaErrorDomain, code: 2048,
            userInfo: ["NSInvalidValue": value])
        r.record("\(name)_localized", e.localizedDescription)
        r.record("\(name)_description", e.description)
        r.record("\(name)_failureReason", e.localizedFailureReason ?? "(nil)")
    }
}
