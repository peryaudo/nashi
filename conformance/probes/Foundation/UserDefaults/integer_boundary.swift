// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_UserDefaults_integer_boundary(_ r: Recorder) {
    let d = UserDefaults(suiteName: "nashi.defaults.integer_boundary")!
    let key = "nashi.defaults.integer_boundary.value"
    defer { d.removeObject(forKey: key) }
    d.set(Int.min, forKey: key)
    r.record("value", String(d.integer(forKey: key)))
}
