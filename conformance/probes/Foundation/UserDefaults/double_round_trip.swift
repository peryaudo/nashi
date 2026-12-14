// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_UserDefaults_double_round_trip(_ r: Recorder) {
    let d = UserDefaults(suiteName: "nashi.defaults.double_round_trip")!
    let key = "nashi.defaults.double_round_trip.value"
    defer { d.removeObject(forKey: key) }
    d.set(Double(1.75), forKey: key)
    r.record("value", String(d.double(forKey: key).bitPattern, radix: 16))
}
