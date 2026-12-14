// SPDX-License-Identifier: Apache-2.0
// E6: other integral Floats on both sides of 10^7.
import Foundation
import ProbeKit

func probe_Foundation_NSRegularExpression_h_error_float_cutoff(_ r: Recorder) {
    let values: [(String, Any)] = [
        ("native_below", Float(9999998)),
        ("boxed_below", NSNumber(value: Float(9999998))),
        ("native_above", Float(10000003)),
        ("boxed_above", NSNumber(value: Float(10000003))),
        ("native_negative_above", -Float(10000030)),
        ("boxed_negative_above", NSNumber(value: -Float(10000030))),
        ("native_far", Float(14000000)),
        ("boxed_far", NSNumber(value: Float(14000000)))
    ]
    for (name, value) in values {
        let e = NSError(
            domain: NSCocoaErrorDomain, code: 2048,
            userInfo: ["NSInvalidValue": value])
        r.record("\(name)_localized", e.localizedDescription)
        r.record("\(name)_description", e.description)
    }
}
