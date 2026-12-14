// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_UserDefaults_string_conversion_variant(_ r: Recorder) {
    let d = UserDefaults(suiteName: "nashi.defaults.string_conversion_variant")!
    let key = "nashi.defaults.string_conversion_variant.value"
    defer { d.removeObject(forKey: key) }
    let inputs: [Any] = [-83, Float(0.2), Data([65])]
    for (index, input) in inputs.enumerated() {
        d.set(input, forKey: key)
        r.record(String(index), d.string(forKey: key))
    }
}
