// SPDX-License-Identifier: Apache-2.0
// E6: how positive floating zero reads, native and boxed.
import Foundation
import ProbeKit

func probe_Foundation_NSRegularExpression_e6_value_positive_zero(_ r: Recorder) {
    let values: [(String, Any)] = [
        ("native_double", 0.0),
        ("boxed_double", NSNumber(value: 0.0)),
        ("native_float", Float(0)),
        ("boxed_float", NSNumber(value: Float(0)))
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
