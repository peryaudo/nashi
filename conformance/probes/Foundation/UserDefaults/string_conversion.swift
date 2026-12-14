// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_UserDefaults_string_conversion(_ r: Recorder) {
    let d = UserDefaults(suiteName: "nashi.defaults.string_conversion")!
    let key = "nashi.defaults.string_conversion.value"
    defer { d.removeObject(forKey: key) }
    let inputs: [Any] = [123, -0.0, 1.5, 0.1 as Double, Float(0.1), true, false, Date(timeIntervalSinceReferenceDate: 1), Data("abc".utf8), [1]]
    for (index, input) in inputs.enumerated() {
        d.set(input, forKey: key)
        r.record(String(index), d.string(forKey: key))
    }
}
