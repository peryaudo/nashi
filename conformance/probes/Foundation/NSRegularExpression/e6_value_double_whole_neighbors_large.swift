// SPDX-License-Identifier: Apache-2.0
// E6: the Doubles next to large whole numbers, up to 10^16.
import Foundation
import ProbeKit

func probe_Foundation_NSRegularExpression_e6_value_double_whole_neighbors_large(_ r: Recorder) {
    let values: [(String, Any)] = [
        ("native_1e6_up", (1e6).nextUp),
        ("boxed_1e6_up", NSNumber(value: (1e6).nextUp)),
        ("native_1e15_down", (1e15).nextDown),
        ("boxed_1e15_down", NSNumber(value: (1e15).nextDown)),
        ("native_1e15_up", (1e15).nextUp),
        ("boxed_1e15_up", NSNumber(value: (1e15).nextUp)),
        ("native_1e16_down", (1e16).nextDown),
        ("boxed_1e16_down", NSNumber(value: (1e16).nextDown)),
        ("native_negative_1e16_down", -((1e16).nextDown)),
        ("boxed_negative_1e16_down", NSNumber(value: -((1e16).nextDown))),
        ("native_negative_1e16_up", -((1e16).nextUp)),
        ("boxed_negative_1e16_up", NSNumber(value: -((1e16).nextUp)))
    ]
    for (name, value) in values {
        let e = NSError(
            domain: NSCocoaErrorDomain, code: 2048,
            userInfo: ["NSInvalidValue": value])
        r.record("\(name)_localized", e.localizedDescription)
        r.record("\(name)_description", e.description)
    }
}
