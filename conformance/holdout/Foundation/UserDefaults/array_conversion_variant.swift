// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_UserDefaults_array_conversion_variant(_ r: Recorder) {
    let d = UserDefaults(suiteName: "nashi.defaults.array_conversion_variant")!
    let key = "nashi.defaults.array_conversion_variant.value"
    defer { d.removeObject(forKey: key) }
    let inputs: [Any] = [["other", ["k": 8]] as [Any], false]
    for (index, input) in inputs.enumerated() {
        d.set(input, forKey: key)
        r.record(String(index), d.array(forKey: key))
    }
}
