// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_UserDefaults_persistent_app_after_removal(_ r: Recorder) {
    let d = UserDefaults.standard
    let key = "nashi.defaults.persistent-app-after-removal"
    guard let domain = Bundle.main.bundleIdentifier else {
        r.record("bundleIdentifierAvailable", false)
        return
    }
    defer { d.removeObject(forKey: key) }
    d.set("written", forKey: key)
    r.record("before", d.persistentDomain(forName: domain)?[key] as? String)
    d.removeObject(forKey: key)
    let result = d.persistentDomain(forName: domain)
    r.record("domainExists", result != nil)
    r.record("domainEmpty", result?.isEmpty)
    r.record("keyRemoved", result?[key] == nil)
}
