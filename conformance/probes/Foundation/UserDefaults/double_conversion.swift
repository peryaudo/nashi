// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_UserDefaults_double_conversion(_ r: Recorder) {
    let d = UserDefaults(suiteName: "nashi.defaults.double_conversion")!
    let key = "nashi.defaults.double_conversion.value"
    defer { d.removeObject(forKey: key) }
    let inputs: [Any] = ["123.4", "1e3", " 1.5", "1.5x", "inf", "nan", "abc", Date(timeIntervalSinceReferenceDate: 1), Int.max, Float(0.1), true, false]
    for (index, input) in inputs.enumerated() {
        d.set(input, forKey: key)
        r.record(String(index), String(d.double(forKey: key).bitPattern, radix: 16))
    }
}
