// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_UserDefaults_float_round_trip(_ r: Recorder) {
    let d = UserDefaults(suiteName: "nashi.defaults.float_round_trip")!
    let key = "nashi.defaults.float_round_trip.value"
    defer { d.removeObject(forKey: key) }
    d.set(Float(1.25), forKey: key)
    r.record("value", String(d.float(forKey: key).bitPattern, radix: 16))
}
