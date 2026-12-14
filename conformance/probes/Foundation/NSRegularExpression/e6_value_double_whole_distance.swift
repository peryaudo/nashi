// SPDX-License-Identifier: Apache-2.0
// E6: Doubles a growing number of units in the last place from 3.
import Foundation
import ProbeKit

func probe_Foundation_NSRegularExpression_e6_value_double_whole_distance(_ r: Recorder) {
    let values: [(String, Any)] = [
        ("native_2_ulps", 3.0 + 2.0 * (3.0).ulp),
        ("boxed_2_ulps", NSNumber(value: 3.0 + 2.0 * (3.0).ulp)),
        ("native_4_ulps", 3.0 + 4.0 * (3.0).ulp),
        ("boxed_4_ulps", NSNumber(value: 3.0 + 4.0 * (3.0).ulp)),
        ("native_8_ulps", 3.0 + 8.0 * (3.0).ulp),
        ("boxed_8_ulps", NSNumber(value: 3.0 + 8.0 * (3.0).ulp)),
        ("native_16_ulps", 3.0 + 16.0 * (3.0).ulp),
        ("boxed_16_ulps", NSNumber(value: 3.0 + 16.0 * (3.0).ulp)),
        ("native_64_ulps", 3.0 + 64.0 * (3.0).ulp),
        ("boxed_64_ulps", NSNumber(value: 3.0 + 64.0 * (3.0).ulp))
    ]
    for (name, value) in values {
        let e = NSError(
            domain: NSCocoaErrorDomain, code: 2048,
            userInfo: ["NSInvalidValue": value])
        r.record("\(name)_localized", e.localizedDescription)
        r.record("\(name)_description", e.description)
    }
}
