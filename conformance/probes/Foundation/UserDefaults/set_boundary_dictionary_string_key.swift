// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_UserDefaults_set_boundary_dictionary_string_key(_ r: Recorder) {
    let defaults = UserDefaults(suiteName: "nashi.defaults.set_boundary_dictionary_string_key")!
    let key = "value"
    defer { defaults.removeObject(forKey: key) }
    let value = ["7": "value"]
    defaults.set(value as Any, forKey: key)
    r.record("roundTrips", defaults.object(forKey: key) as? [String: String] == value)
}
