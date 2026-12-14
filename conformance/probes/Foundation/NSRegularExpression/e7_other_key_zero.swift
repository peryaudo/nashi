// SPDX-License-Identifier: Apache-2.0
// E7: how floating zero of either sign reads under another user-info key.
import Foundation
import ProbeKit

func probe_Foundation_NSRegularExpression_e7_other_key_zero(_ r: Recorder) {
    let values: [(String, Any)] = [
        ("native_double", 0.0),
        ("boxed_double", NSNumber(value: 0.0)),
        ("native_float", Float(0)),
        ("boxed_float", NSNumber(value: Float(0))),
        ("native_negative_double", -0.0),
        ("boxed_negative_double", NSNumber(value: -0.0))
    ]
    for (name, value) in values {
        let e = NSError(
            domain: NSCocoaErrorDomain, code: 2048,
            userInfo: ["NSOtherKey": value])
        r.record("\(name)_description", e.description)
    }
}
