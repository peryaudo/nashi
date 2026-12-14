// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_UserDefaults_data_conversion(_ r: Recorder) {
    let d = UserDefaults(suiteName: "nashi.defaults.data_conversion")!
    let key = "nashi.defaults.data_conversion.value"
    defer { d.removeObject(forKey: key) }
    let inputs: [Any] = ["one", [1], 1]
    for (index, input) in inputs.enumerated() {
        d.set(input, forKey: key)
        r.record(String(index), d.data(forKey: key).map { Array($0) })
    }
}
