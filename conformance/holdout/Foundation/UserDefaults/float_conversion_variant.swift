// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_UserDefaults_float_conversion_variant(_ r: Recorder) {
    let d = UserDefaults(suiteName: "nashi.defaults.float_conversion_variant")!
    let key = "nashi.defaults.float_conversion_variant.value"
    defer { d.removeObject(forKey: key) }
    let inputs: [Any] = [" 2.5x", "-inf", -1e300]
    for (index, input) in inputs.enumerated() {
        d.set(input, forKey: key)
        r.record(String(index), String(d.float(forKey: key).bitPattern, radix: 16))
    }
}
