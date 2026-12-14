// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_UserDefaults_string_missing(_ r: Recorder) {
    let d = UserDefaults(suiteName: "nashi.defaults.string_missing")!
    let key = "nashi.defaults.string_missing.value"
    defer { d.removeObject(forKey: key) }
    r.record("value", d.string(forKey: key))
}
