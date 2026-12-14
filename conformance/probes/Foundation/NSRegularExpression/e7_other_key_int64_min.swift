// SPDX-License-Identifier: Apache-2.0
// E7: the Doubles at and next to -2^63 under another user-info key.
import Foundation
import ProbeKit

func probe_Foundation_NSRegularExpression_e7_other_key_int64_min(_ r: Recorder) {
    let values: [(String, Any)] = [
        ("native_inside", (-0x1p63).nextUp),
        ("boxed_inside", NSNumber(value: (-0x1p63).nextUp)),
        ("native_at", -0x1p63),
        ("boxed_at", NSNumber(value: -0x1p63)),
        ("native_outside", (-0x1p63).nextDown),
        ("boxed_outside", NSNumber(value: (-0x1p63).nextDown))
    ]
    for (name, value) in values {
        let e = NSError(
            domain: NSCocoaErrorDomain, code: 2048,
            userInfo: ["NSOtherKey": value])
        r.record("\(name)_description", e.description)
    }
}
