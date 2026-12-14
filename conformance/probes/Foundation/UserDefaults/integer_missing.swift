// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_UserDefaults_integer_missing(_ r: Recorder) {
    let d = UserDefaults(suiteName: "nashi.defaults.integer_missing")!
    let key = "nashi.defaults.integer_missing.value"
    defer { d.removeObject(forKey: key) }
    r.record("value", String(d.integer(forKey: key)))
}
