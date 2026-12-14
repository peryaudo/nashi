// SPDX-License-Identifier: Apache-2.0
// E6: integral Doubles of 17 digits, from just above 1e16 to just below 1e17.
import Foundation
import ProbeKit

func probe_Foundation_NSRegularExpression_e6_value_double_seventeen_digits(_ r: Recorder) {
    let values: [(String, Any)] = [
        ("native_above_1e16", (1e16).nextUp),
        ("boxed_above_1e16", NSNumber(value: (1e16).nextUp)),
        ("native_2p54", 0x1p54),
        ("boxed_2p54", NSNumber(value: 0x1p54)),
        ("native_5e16", 5e16),
        ("boxed_5e16", NSNumber(value: 5e16)),
        ("native_below_1e17", (1e17).nextDown),
        ("boxed_below_1e17", NSNumber(value: (1e17).nextDown)),
        ("native_negative_above_1e16", -((1e16).nextUp)),
        ("boxed_negative_above_1e16", NSNumber(value: -((1e16).nextUp))),
        ("native_negative_below_1e17", -((1e17).nextDown)),
        ("boxed_negative_below_1e17", NSNumber(value: -((1e17).nextDown)))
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
