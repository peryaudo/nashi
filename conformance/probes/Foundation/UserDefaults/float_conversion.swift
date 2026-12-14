// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_UserDefaults_float_conversion(_ r: Recorder) {
    let d = UserDefaults(suiteName: "nashi.defaults.float_conversion")!
    let key = "nashi.defaults.float_conversion.value"
    defer { d.removeObject(forKey: key) }
    let inputs: [Any] = ["123.4", "1e3", " 1.5", "1.5x", "inf", "nan", "abc", Date(timeIntervalSinceReferenceDate: 1), Int.max, 1e300, true, false]
    for (index, input) in inputs.enumerated() {
        d.set(input, forKey: key)
        r.record(String(index), String(d.float(forKey: key).bitPattern, radix: 16))
    }
}
