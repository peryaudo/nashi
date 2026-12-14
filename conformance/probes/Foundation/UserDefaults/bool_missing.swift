// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_UserDefaults_bool_missing(_ r: Recorder) {
    let d = UserDefaults(suiteName: "nashi.defaults.bool_missing")!
    let key = "nashi.defaults.bool_missing.value"
    defer { d.removeObject(forKey: key) }
    r.record("value", d.bool(forKey: key))
}
