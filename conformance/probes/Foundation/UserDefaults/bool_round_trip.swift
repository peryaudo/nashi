// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_UserDefaults_bool_round_trip(_ r: Recorder) {
    let d = UserDefaults(suiteName: "nashi.defaults.bool_round_trip")!
    let key = "nashi.defaults.bool_round_trip.value"
    defer { d.removeObject(forKey: key) }
    d.set(true, forKey: key)
    r.record("value", d.bool(forKey: key))
}
