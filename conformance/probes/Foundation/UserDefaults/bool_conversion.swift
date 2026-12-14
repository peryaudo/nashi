// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_UserDefaults_bool_conversion(_ r: Recorder) {
    let d = UserDefaults(suiteName: "nashi.defaults.bool_conversion")!
    let key = "nashi.defaults.bool_conversion.value"
    defer { d.removeObject(forKey: key) }
    let inputs: [Any] = ["true", "YES", "1", "yes", "TRUE", "Y", "no", "NO", "0", "abc", "", 2, -1, 0, 0.5, 0.0, Date(timeIntervalSinceReferenceDate: 1), Data([1]), [1]]
    for (index, input) in inputs.enumerated() {
        d.set(input, forKey: key)
        r.record(String(index), d.bool(forKey: key))
    }
}
