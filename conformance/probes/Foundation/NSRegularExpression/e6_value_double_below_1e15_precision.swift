// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSRegularExpression_e6_value_double_below_1e15_precision(_ r: Recorder) {
    let midpoint: Double = 999_999_999_999_999.25
    let samples = [
        ("previous", midpoint.nextDown),
        ("sample", midpoint),
        ("next", midpoint.nextUp)
    ]
    for (name, value) in samples {
        let native = NSError(
            domain: NSCocoaErrorDomain, code: 2048,
            userInfo: ["NSInvalidValue": value])
        let boxed = NSError(
            domain: NSCocoaErrorDomain, code: 2048,
            userInfo: ["NSInvalidValue": NSNumber(value: value)])
        r.record("native_\(name)", native.localizedDescription)
        r.record("boxed_\(name)", boxed.localizedDescription)
    }
}
