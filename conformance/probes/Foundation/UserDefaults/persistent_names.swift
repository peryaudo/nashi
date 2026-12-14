// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_UserDefaults_persistent_names(_ r: Recorder) {
    let d = UserDefaults.standard
    guard let app = Bundle.main.bundleIdentifier else {
        r.record("bundleIdentifierAvailable", false)
        return
    }
    let key = "nashi.defaults.persistent-names"
    defer { d.removeObject(forKey: key) }
    r.record("before", d.persistentDomainNames().contains { $0 as? String == app })
    d.set(7, forKey: key)
    r.record("after", d.persistentDomainNames().contains { $0 as? String == app })
}
