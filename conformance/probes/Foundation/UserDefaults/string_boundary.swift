// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_UserDefaults_string_boundary(_ r: Recorder) {
    let d = UserDefaults(suiteName: "nashi.defaults.string_boundary")!
    let key = "nashi.defaults.string_boundary.value"
    defer { d.removeObject(forKey: key) }
    d.set("", forKey: key)
    r.record("value", d.string(forKey: key))
}
