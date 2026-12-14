// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_UserDefaults_bool_conversion_variant(_ r: Recorder) {
    let d = UserDefaults(suiteName: "nashi.defaults.bool_conversion_variant")!
    let key = "nashi.defaults.bool_conversion_variant.value"
    defer { d.removeObject(forKey: key) }
    let inputs: [Any] = ["TrUe", -2, 0.25]
    for (index, input) in inputs.enumerated() {
        d.set(input, forKey: key)
        r.record(String(index), d.bool(forKey: key))
    }
}
