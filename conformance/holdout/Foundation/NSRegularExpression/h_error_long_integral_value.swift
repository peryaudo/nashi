// SPDX-License-Identifier: Apache-2.0
// E6: other integral Doubles between 1e16 and 1e17.
import Foundation
import ProbeKit

func probe_Foundation_NSRegularExpression_h_error_long_integral_value(_ r: Recorder) {
    let values: [(String, Any)] = [
        ("native_mid", 23456789012345678.0),
        ("boxed_mid", NSNumber(value: 23456789012345678.0)),
        ("native_high", 8.7e16),
        ("boxed_high", NSNumber(value: 8.7e16)),
        ("native_negative", -3.0e16),
        ("boxed_negative", NSNumber(value: -3.0e16))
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
