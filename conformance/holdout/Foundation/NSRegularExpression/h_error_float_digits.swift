// SPDX-License-Identifier: Apache-2.0
// E6: other large and fractional Floats.
import Foundation
import ProbeKit

func probe_Foundation_NSRegularExpression_h_error_float_digits(_ r: Recorder) {
    let values: [(String, Any)] = [
        ("native_root3_1e12", Float(3).squareRoot() * 1e12),
        ("boxed_root3_1e12", NSNumber(value: Float(3).squareRoot() * 1e12)),
        ("native_2p25", Float(33554432)),
        ("boxed_2p25", NSNumber(value: Float(33554432))),
        ("native_negative_7e18", -Float(7e18)),
        ("boxed_negative_7e18", NSNumber(value: -Float(7e18))),
        ("native_two_thirds", Float(2) / 3),
        ("boxed_two_thirds", NSNumber(value: Float(2) / 3))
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
