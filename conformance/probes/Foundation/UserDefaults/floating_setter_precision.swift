// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_UserDefaults_floating_setter_precision(_ r: Recorder) {
    let d = UserDefaults(suiteName: "nashi.defaults.floating-setter-precision")!
    let key = "nashi.defaults.floating-setter-precision.key"
    defer { d.removeObject(forKey: key) }
    d.set(Float(0.1), forKey: key)
    r.record("widened", String(d.double(forKey: key).bitPattern, radix: 16))
    d.set(1e300 as Double, forKey: key)
    r.record("narrowed", String(d.float(forKey: key).bitPattern, radix: 16))
}
