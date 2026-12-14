// SPDX-License-Identifier: Apache-2.0
// E6: the digits and exponent form of small Doubles, native and boxed.
import Foundation
import ProbeKit

func probe_Foundation_NSRegularExpression_e6_value_double_small(_ r: Recorder) {
    let values: [(String, Any)] = [
        ("native_tenth", 0.1),
        ("boxed_tenth", NSNumber(value: 0.1)),
        ("native_1e_minus4", 1e-4),
        ("boxed_1e_minus4", NSNumber(value: 1e-4)),
        ("native_1e_minus5", 1e-5),
        ("boxed_1e_minus5", NSNumber(value: 1e-5)),
        ("native_1e_minus7", 1e-7),
        ("boxed_1e_minus7", NSNumber(value: 1e-7)),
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
