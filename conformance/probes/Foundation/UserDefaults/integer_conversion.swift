// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_UserDefaults_integer_conversion(_ r: Recorder) {
    let d = UserDefaults(suiteName: "nashi.defaults.integer_conversion")!
    let key = "nashi.defaults.integer_conversion.value"
    defer { d.removeObject(forKey: key) }
    let inputs: [Any] = [2.67, -2.67, 2.5, 1e30, Double.nan, "123", " 123", "123abc", "12.7", "1e3", "0x10", "abc", Date(timeIntervalSinceReferenceDate: 1), Int.max, Int64.min]
    for (index, input) in inputs.enumerated() {
        d.set(input, forKey: key)
        r.record(String(index), String(d.integer(forKey: key)))
    }
}
