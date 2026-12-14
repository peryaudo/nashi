// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_UserDefaults_string_array_round_trip(_ r: Recorder) {
    let d = UserDefaults(suiteName: "nashi.defaults.string_array_round_trip")!
    let key = "nashi.defaults.string_array_round_trip.value"
    defer { d.removeObject(forKey: key) }
    d.set(["one", "two"], forKey: key)
    r.record("value", d.stringArray(forKey: key))
}
