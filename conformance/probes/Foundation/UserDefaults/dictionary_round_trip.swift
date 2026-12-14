// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_UserDefaults_dictionary_round_trip(_ r: Recorder) {
    let d = UserDefaults(suiteName: "nashi.defaults.dictionary_round_trip")!
    let key = "nashi.defaults.dictionary_round_trip.value"
    defer { d.removeObject(forKey: key) }
    d.set(["k": ["v"]], forKey: key)
    r.record("value", d.dictionary(forKey: key) as? [String: [String]])
}
