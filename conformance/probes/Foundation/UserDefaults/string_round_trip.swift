// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_UserDefaults_string_round_trip(_ r: Recorder) {
    let d = UserDefaults(suiteName: "nashi.defaults.string_round_trip")!
    let key = "nashi.defaults.string_round_trip.value"
    defer { d.removeObject(forKey: key) }
    d.set("text", forKey: key)
    r.record("value", d.string(forKey: key))
}
