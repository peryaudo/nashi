// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_UserDefaults_string_array_conversion(_ r: Recorder) {
    let d = UserDefaults(suiteName: "nashi.defaults.string_array_conversion")!
    let key = "nashi.defaults.string_array_conversion.value"
    defer { d.removeObject(forKey: key) }
    let inputs: [Any] = [[1], ["one", 2] as [Any], "one"]
    for (index, input) in inputs.enumerated() {
        d.set(input, forKey: key)
        r.record(String(index), d.stringArray(forKey: key))
    }
}
