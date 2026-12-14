// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_UserDefaults_array_boundary(_ r: Recorder) {
    let d = UserDefaults(suiteName: "nashi.defaults.array_boundary")!
    let key = "nashi.defaults.array_boundary.value"
    defer { d.removeObject(forKey: key) }
    d.set([Int](), forKey: key)
    r.record("value", d.array(forKey: key))
}
