// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_UserDefaults_integer_round_trip(_ r: Recorder) {
    let d = UserDefaults(suiteName: "nashi.defaults.integer_round_trip")!
    let key = "nashi.defaults.integer_round_trip.value"
    defer { d.removeObject(forKey: key) }
    d.set(47, forKey: key)
    r.record("value", String(d.integer(forKey: key)))
}
