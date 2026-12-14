// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_UserDefaults_array_missing(_ r: Recorder) {
    let d = UserDefaults(suiteName: "nashi.defaults.array_missing")!
    let key = "nashi.defaults.array_missing.value"
    defer { d.removeObject(forKey: key) }
    r.record("value", d.array(forKey: key))
}
