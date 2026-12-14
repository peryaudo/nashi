// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_UserDefaults_key_spelling(_ r: Recorder) {
    let domain = "nashi.defaults.key-spelling"
    let d = UserDefaults(suiteName: domain)!
    defer { d.removePersistentDomain(forName: domain) }
    for key in ["", "nashi.defaults.key-spelling", "nashi/defaults/key-spelling"] {
        d.set("stored", forKey: key)
        r.record(key.isEmpty ? "empty" : key, d.string(forKey: key))
    }
}
