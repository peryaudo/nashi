// SPDX-License-Identifier: Apache-2.0
// E6: the Doubles next to other whole numbers, of either sign.
import Foundation
import ProbeKit

func probe_Foundation_NSRegularExpression_h_error_whole_neighbors(_ r: Recorder) {
    let values: [(String, Any)] = [
        ("native_5_down", (5.0).nextDown),
        ("boxed_5_down", NSNumber(value: (5.0).nextDown)),
        ("native_1000_up", (1000.0).nextUp),
        ("boxed_1000_up", NSNumber(value: (1000.0).nextUp)),
        ("native_negative_7_up", -((7.0).nextUp)),
        ("boxed_negative_7_up", NSNumber(value: -((7.0).nextUp))),
        ("native_negative_1e15_down", -((1e15).nextDown)),
        ("boxed_negative_1e15_down", NSNumber(value: -((1e15).nextDown))),
        ("native_9_ulps", 9.0 + 4.0 * (9.0).ulp),
        ("boxed_9_ulps", NSNumber(value: 9.0 + 4.0 * (9.0).ulp))
    ]
    for (name, value) in values {
        let e = NSError(
            domain: NSCocoaErrorDomain, code: 2048,
            userInfo: ["NSInvalidValue": value])
        r.record("\(name)_localized", e.localizedDescription)
        r.record("\(name)_description", e.description)
    }
}
