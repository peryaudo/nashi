// SPDX-License-Identifier: Apache-2.0
// E6: Doubles 2, 4 and 8 units in the last place from 10^15.
import Foundation
import ProbeKit

func probe_Foundation_NSRegularExpression_e6_value_double_whole_distance_1e15(_ r: Recorder) {
    let values: [(String, Any)] = [
        ("native_2_ulps_down", (1e15) - 2.0 * (1e15).ulp),
        ("boxed_2_ulps_down", NSNumber(value: (1e15) - 2.0 * (1e15).ulp)),
        ("native_2_ulps_up", (1e15) + 2.0 * (1e15).ulp),
        ("boxed_2_ulps_up", NSNumber(value: (1e15) + 2.0 * (1e15).ulp)),
        ("native_4_ulps_down", (1e15) - 4.0 * (1e15).ulp),
        ("boxed_4_ulps_down", NSNumber(value: (1e15) - 4.0 * (1e15).ulp)),
        ("native_4_ulps_up", (1e15) + 4.0 * (1e15).ulp),
        ("boxed_4_ulps_up", NSNumber(value: (1e15) + 4.0 * (1e15).ulp)),
        ("native_8_ulps_down", (1e15) - 8.0 * (1e15).ulp),
        ("boxed_8_ulps_down", NSNumber(value: (1e15) - 8.0 * (1e15).ulp)),
        ("native_8_ulps_up", (1e15) + 8.0 * (1e15).ulp),
        ("boxed_8_ulps_up", NSNumber(value: (1e15) + 8.0 * (1e15).ulp))
    ]
    for (name, value) in values {
        let e = NSError(
            domain: NSCocoaErrorDomain, code: 2048,
            userInfo: ["NSInvalidValue": value])
        r.record("\(name)_localized", e.localizedDescription)
        r.record("\(name)_description", e.description)
    }
}
