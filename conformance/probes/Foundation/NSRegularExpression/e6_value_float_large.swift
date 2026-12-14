// SPDX-License-Identifier: Apache-2.0
// E6: large Floats, whose digits and exponent tell the Float precision.
import Foundation
import ProbeKit

func probe_Foundation_NSRegularExpression_e6_value_float_large(_ r: Recorder) {
    let values: [(String, Any)] = [
        ("native_root2_1e17", Float(2).squareRoot() * 1e17),
        ("boxed_root2_1e17", NSNumber(value: Float(2).squareRoot() * 1e17)),
        ("native_1e7", Float(1e7)),
        ("boxed_1e7", NSNumber(value: Float(1e7))),
        ("native_2p24", Float(16777216)),
        ("boxed_2p24", NSNumber(value: Float(16777216))),
        ("native_1e15", Float(1e15)),
        ("boxed_1e15", NSNumber(value: Float(1e15))),
        ("native_1e16", Float(1e16)),
        ("boxed_1e16", NSNumber(value: Float(1e16))),
        ("native_1e20", Float(1e20)),
        ("boxed_1e20", NSNumber(value: Float(1e20))),
        ("native_negative_123456789", -Float(123456789)),
        ("boxed_negative_123456789", NSNumber(value: -Float(123456789))),
        ("native_greatest", Float.greatestFiniteMagnitude),
        ("boxed_greatest", NSNumber(value: Float.greatestFiniteMagnitude))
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
