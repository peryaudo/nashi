// SPDX-License-Identifier: Apache-2.0
// E6: how integral floating values read, native and boxed.
import Foundation
import ProbeKit

func probe_Foundation_NSRegularExpression_e6_value_double_integral(_ r: Recorder) {
    let values: [(String, Any)] = [
        ("native_two", 2.0),
        ("boxed_two", NSNumber(value: 2.0)),
        ("native_negative_zero", -0.0),
        ("boxed_negative_zero", NSNumber(value: -0.0)),
        ("native_float_two", Float(2)),
        ("boxed_float_two", NSNumber(value: Float(2))),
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
