// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_UserDefaults_float_boundary(_ r: Recorder) {
    let d = UserDefaults(suiteName: "nashi.defaults.float_boundary")!
    let key = "nashi.defaults.float_boundary.value"
    defer { d.removeObject(forKey: key) }
    d.set(Float.leastNonzeroMagnitude, forKey: key)
    r.record("value", String(d.float(forKey: key).bitPattern, radix: 16))
}
