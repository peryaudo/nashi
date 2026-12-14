// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_UserDefaults_invalid_dictionary(_ r: Recorder) {
    let d = UserDefaults(suiteName: "nashi.defaults.invalid_dictionary")!
    let key = "nashi.defaults.invalid_dictionary.value"
    defer { d.removeObject(forKey: key) }
    d.set([7: "value"] as Any, forKey: key)
    r.record("stored", d.object(forKey: key) != nil)
}
