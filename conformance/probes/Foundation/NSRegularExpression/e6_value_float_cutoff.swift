// SPDX-License-Identifier: Apache-2.0
// E6: the integral Floats around 10^7, where fixed digits may end.
import Foundation
import ProbeKit

func probe_Foundation_NSRegularExpression_e6_value_float_cutoff(_ r: Recorder) {
    let values: [(String, Any)] = [
        ("native_1e7_down", Float(1e7).nextDown),
        ("boxed_1e7_down", NSNumber(value: Float(1e7).nextDown)),
        ("native_1e7_up", Float(1e7).nextUp),
        ("boxed_1e7_up", NSNumber(value: Float(1e7).nextUp)),
        ("native_negative_1e7", -Float(1e7)),
        ("boxed_negative_1e7", NSNumber(value: -Float(1e7))),
        ("native_negative_1e7_up", -(Float(1e7).nextUp)),
        ("boxed_negative_1e7_up", NSNumber(value: -(Float(1e7).nextUp)))
    ]
    for (name, value) in values {
        let e = NSError(
            domain: NSCocoaErrorDomain, code: 2048,
            userInfo: ["NSInvalidValue": value])
        r.record("\(name)_localized", e.localizedDescription)
        r.record("\(name)_description", e.description)
    }
}
