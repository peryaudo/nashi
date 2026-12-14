// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_UserDefaults_integer_conversion_variant(_ r: Recorder) {
    let d = UserDefaults(suiteName: "nashi.defaults.integer_conversion_variant")!
    let key = "nashi.defaults.integer_conversion_variant.value"
    defer { d.removeObject(forKey: key) }
    let inputs: [Any] = [-4.75, " 87x", Int16.min]
    for (index, input) in inputs.enumerated() {
        d.set(input, forKey: key)
        r.record(String(index), String(d.integer(forKey: key)))
    }
}
