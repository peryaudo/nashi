// SPDX-License-Identifier: Apache-2.0
// E6: where a large Double turns to exponent form, native and boxed.
import Foundation
import ProbeKit

func probe_Foundation_NSRegularExpression_e6_value_double_large(_ r: Recorder) {
    let values: [(String, Any)] = [
        ("native_1e15", 1e15),
        ("boxed_1e15", NSNumber(value: 1e15)),
        ("native_1e16", 1e16),
        ("boxed_1e16", NSNumber(value: 1e16)),
        ("native_1e20", 1e20),
        ("boxed_1e20", NSNumber(value: 1e20)),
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
