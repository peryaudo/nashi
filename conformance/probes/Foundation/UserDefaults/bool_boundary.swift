// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_UserDefaults_bool_boundary(_ r: Recorder) {
    let d = UserDefaults(suiteName: "nashi.defaults.bool_boundary")!
    let key = "nashi.defaults.bool_boundary.value"
    defer { d.removeObject(forKey: key) }
    d.set(false, forKey: key)
    r.record("value", d.bool(forKey: key))
}
