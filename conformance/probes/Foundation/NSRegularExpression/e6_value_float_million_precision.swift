// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSRegularExpression_e6_value_float_million_precision(_ r: Recorder) {
    let midpoint: Float = 1_000_000.25
    let samples = [
        ("previous", midpoint.nextDown),
        ("sample", midpoint),
        ("next", midpoint.nextUp),
        ("even_lower_whole_tie", midpoint + 0.25),
        ("odd_lower_whole_tie", midpoint + 1.25)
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
