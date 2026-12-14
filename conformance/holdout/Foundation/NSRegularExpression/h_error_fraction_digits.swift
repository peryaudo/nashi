// SPDX-License-Identifier: Apache-2.0
// E6: other fractional Doubles with 16 or 17 significant digits.
import Foundation
import ProbeKit

func probe_Foundation_NSRegularExpression_h_error_fraction_digits(_ r: Recorder) {
    let values: [(String, Any)] = [
        ("native_ten_up", (10.0).nextUp),
        ("boxed_ten_up", NSNumber(value: (10.0).nextUp)),
        ("native_root3", (3.0).squareRoot()),
        ("boxed_root3", NSNumber(value: (3.0).squareRoot())),
        ("native_negative_two_thirds", -(2.0 / 3.0)),
        ("boxed_negative_two_thirds", NSNumber(value: -(2.0 / 3.0)))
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
