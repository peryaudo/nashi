// SPDX-License-Identifier: Apache-2.0
// E6: the Doubles next to 2 and 10 on both sides, and their negatives.
import Foundation
import ProbeKit

func probe_Foundation_NSRegularExpression_e6_value_double_whole_neighbors(_ r: Recorder) {
    let values: [(String, Any)] = [
        ("native_2_down", (2.0).nextDown),
        ("boxed_2_down", NSNumber(value: (2.0).nextDown)),
        ("native_2_up", (2.0).nextUp),
        ("boxed_2_up", NSNumber(value: (2.0).nextUp)),
        ("native_10_down", (10.0).nextDown),
        ("boxed_10_down", NSNumber(value: (10.0).nextDown)),
        ("native_10_up", (10.0).nextUp),
        ("boxed_10_up", NSNumber(value: (10.0).nextUp)),
        ("native_negative_2_down", -((2.0).nextDown)),
        ("boxed_negative_2_down", NSNumber(value: -((2.0).nextDown))),
        ("native_negative_2_up", -((2.0).nextUp)),
        ("boxed_negative_2_up", NSNumber(value: -((2.0).nextUp))),
        ("native_negative_10_down", -((10.0).nextDown)),
        ("boxed_negative_10_down", NSNumber(value: -((10.0).nextDown))),
        ("native_negative_10_up", -((10.0).nextUp)),
        ("boxed_negative_10_up", NSNumber(value: -((10.0).nextUp)))
    ]
    for (name, value) in values {
        let e = NSError(
            domain: NSCocoaErrorDomain, code: 2048,
            userInfo: ["NSInvalidValue": value])
        r.record("\(name)_localized", e.localizedDescription)
        r.record("\(name)_description", e.description)
    }
}
