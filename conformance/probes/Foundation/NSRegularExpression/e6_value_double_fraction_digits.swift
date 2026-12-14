// SPDX-License-Identifier: Apache-2.0
// E6: fractional Doubles below 1e16 that need 16 or 17 significant digits.
import Foundation
import ProbeKit

func probe_Foundation_NSRegularExpression_e6_value_double_fraction_digits(_ r: Recorder) {
    let values: [(String, Any)] = [
        ("native_one_up", (1.0).nextUp),
        ("boxed_one_up", NSNumber(value: (1.0).nextUp)),
        ("native_one_down", (1.0).nextDown),
        ("boxed_one_down", NSNumber(value: (1.0).nextDown)),
        ("native_sum", 0.1 + 0.2),
        ("boxed_sum", NSNumber(value: 0.1 + 0.2)),
        ("native_root2", (2.0).squareRoot()),
        ("boxed_root2", NSNumber(value: (2.0).squareRoot())),
        ("native_third", 1.0 / 3.0),
        ("boxed_third", NSNumber(value: 1.0 / 3.0)),
        ("native_negative_hundred_up", -((100.0).nextUp)),
        ("boxed_negative_hundred_up", NSNumber(value: -((100.0).nextUp))),
        ("native_tiny_up", (1e-5).nextUp),
        ("boxed_tiny_up", NSNumber(value: (1e-5).nextUp))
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
