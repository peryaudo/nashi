// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_UserDefaults_float_missing(_ r: Recorder) {
    let d = UserDefaults(suiteName: "nashi.defaults.float_missing")!
    let key = "nashi.defaults.float_missing.value"
    defer { d.removeObject(forKey: key) }
    r.record("value", String(d.float(forKey: key).bitPattern, radix: 16))
}
