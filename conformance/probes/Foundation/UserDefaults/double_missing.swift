// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_UserDefaults_double_missing(_ r: Recorder) {
    let d = UserDefaults(suiteName: "nashi.defaults.double_missing")!
    let key = "nashi.defaults.double_missing.value"
    defer { d.removeObject(forKey: key) }
    r.record("value", String(d.double(forKey: key).bitPattern, radix: 16))
}
