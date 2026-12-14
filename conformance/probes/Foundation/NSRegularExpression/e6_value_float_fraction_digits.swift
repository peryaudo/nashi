// SPDX-License-Identifier: Apache-2.0
// E6: fractional Floats that need more than 7 significant digits.
import Foundation
import ProbeKit

func probe_Foundation_NSRegularExpression_e6_value_float_fraction_digits(_ r: Recorder) {
    let values: [(String, Any)] = [
        ("native_third", Float(1) / 3),
        ("boxed_third", NSNumber(value: Float(1) / 3)),
        ("native_one_up", Float(1).nextUp),
        ("boxed_one_up", NSNumber(value: Float(1).nextUp)),
        ("native_root2", Float(2).squareRoot()),
        ("boxed_root2", NSNumber(value: Float(2).squareRoot())),
        ("native_thousand_up", Float(1000).nextUp),
        ("boxed_thousand_up", NSNumber(value: Float(1000).nextUp)),
        ("native_negative_one_down", -(Float(1).nextDown)),
        ("boxed_negative_one_down", NSNumber(value: -(Float(1).nextDown)))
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
