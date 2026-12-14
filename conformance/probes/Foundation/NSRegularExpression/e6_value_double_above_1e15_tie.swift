// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSRegularExpression_e6_value_double_above_1e15_tie(_ r: Recorder) {
    let midpoint: Double = 1_000_000_000_000_001.5
    let samples = [
        ("previous", midpoint.nextDown),
        ("sample", midpoint),
        ("next", midpoint.nextUp),
        ("even_lower_whole_tie", midpoint + 1)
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
