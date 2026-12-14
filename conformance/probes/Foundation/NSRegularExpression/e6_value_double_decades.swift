// SPDX-License-Identifier: Apache-2.0
// E6: the Doubles 1e17 to 1e19, between the sampled 1e16 and 1e20.
import Foundation
import ProbeKit

func probe_Foundation_NSRegularExpression_e6_value_double_decades(_ r: Recorder) {
    let values: [(String, Any)] = [
        ("native_1e17", 1e17),
        ("boxed_1e17", NSNumber(value: 1e17)),
        ("native_1e18", 1e18),
        ("boxed_1e18", NSNumber(value: 1e18)),
        ("native_1e19", 1e19),
        ("boxed_1e19", NSNumber(value: 1e19))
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
