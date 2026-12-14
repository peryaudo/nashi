// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_UserDefaults_dictionary_missing(_ r: Recorder) {
    let d = UserDefaults(suiteName: "nashi.defaults.dictionary_missing")!
    let key = "nashi.defaults.dictionary_missing.value"
    defer { d.removeObject(forKey: key) }
    r.record("value", d.dictionary(forKey: key))
}
