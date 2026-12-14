// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_UserDefaults_string_array_conversion_variant(_ r: Recorder) {
    let d = UserDefaults(suiteName: "nashi.defaults.string_array_conversion_variant")!
    let key = "nashi.defaults.string_array_conversion_variant.value"
    defer { d.removeObject(forKey: key) }
    let inputs: [Any] = [["other", 3] as [Any], ["other"]]
    for (index, input) in inputs.enumerated() {
        d.set(input, forKey: key)
        r.record(String(index), d.stringArray(forKey: key))
    }
}
