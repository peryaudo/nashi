// SPDX-License-Identifier: Apache-2.0
// E6: integral Floats between 10^7 and 2^24, to bracket a later cutoff.
import Foundation
import ProbeKit

func probe_Foundation_NSRegularExpression_e6_value_float_above_cutoff(_ r: Recorder) {
    let values: [(String, Any)] = [
        ("native_10000010", Float(10000010)),
        ("boxed_10000010", NSNumber(value: Float(10000010))),
        ("native_10000100", Float(10000100)),
        ("boxed_10000100", NSNumber(value: Float(10000100))),
        ("native_10001000", Float(10001000)),
        ("boxed_10001000", NSNumber(value: Float(10001000))),
        ("native_10100000", Float(10100000)),
        ("boxed_10100000", NSNumber(value: Float(10100000))),
        ("native_11000000", Float(11000000)),
        ("boxed_11000000", NSNumber(value: Float(11000000))),
        ("native_12500000", Float(12500000)),
        ("boxed_12500000", NSNumber(value: Float(12500000))),
        ("native_16000000", Float(16000000)),
        ("boxed_16000000", NSNumber(value: Float(16000000))),
        ("native_16777215", Float(16777215)),
        ("boxed_16777215", NSNumber(value: Float(16777215)))
    ]
    for (name, value) in values {
        let e = NSError(
            domain: NSCocoaErrorDomain, code: 2048,
            userInfo: ["NSInvalidValue": value])
        r.record("\(name)_localized", e.localizedDescription)
        r.record("\(name)_description", e.description)
    }
}
