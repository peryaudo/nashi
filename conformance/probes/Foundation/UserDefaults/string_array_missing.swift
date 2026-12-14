// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_UserDefaults_string_array_missing(_ r: Recorder) {
    let d = UserDefaults(suiteName: "nashi.defaults.string_array_missing")!
    let key = "nashi.defaults.string_array_missing.value"
    defer { d.removeObject(forKey: key) }
    r.record("value", d.stringArray(forKey: key))
}
