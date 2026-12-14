// SPDX-License-Identifier: Apache-2.0
// E6: the Doubles at and next to 2^63 as invalid values, native and boxed.
import Foundation
import ProbeKit

func probe_Foundation_NSRegularExpression_e6_value_double_int64_max(_ r: Recorder) {
    let values: [(String, Any)] = [
        ("native_below", (0x1p63).nextDown),
        ("boxed_below", NSNumber(value: (0x1p63).nextDown)),
        ("native_at", 0x1p63),
        ("boxed_at", NSNumber(value: 0x1p63)),
        ("native_above", (0x1p63).nextUp),
        ("boxed_above", NSNumber(value: (0x1p63).nextUp))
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
