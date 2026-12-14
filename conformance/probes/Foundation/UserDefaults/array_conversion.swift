// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_UserDefaults_array_conversion(_ r: Recorder) {
    let d = UserDefaults(suiteName: "nashi.defaults.array_conversion")!
    let key = "nashi.defaults.array_conversion.value"
    defer { d.removeObject(forKey: key) }
    let inputs: [Any] = ["one", ["k": 1], Data([1])]
    for (index, input) in inputs.enumerated() {
        d.set(input, forKey: key)
        r.record(String(index), d.array(forKey: key))
    }
}
