// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_UserDefaults_double_boundary(_ r: Recorder) {
    let d = UserDefaults(suiteName: "nashi.defaults.double_boundary")!
    let key = "nashi.defaults.double_boundary.value"
    defer { d.removeObject(forKey: key) }
    d.set(Double.leastNonzeroMagnitude, forKey: key)
    r.record("value", String(d.double(forKey: key).bitPattern, radix: 16))
}
