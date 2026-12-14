// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_UserDefaults_persistent_replacement(_ r: Recorder) {
    let name = "nashi.defaults.persistent-replacement"
    let d = UserDefaults(suiteName: name)!
    defer { d.removePersistentDomain(forName: name) }
    r.record("before", d.persistentDomain(forName: name) as? [String: Int])
    d.setPersistentDomain(["first": 3, "old": 0], forName: name)
    r.record("domain", d.persistentDomain(forName: name) as? [String: Int])
    d.setPersistentDomain(["first": 8], forName: name)
    r.record("replacement", d.persistentDomain(forName: name) as? [String: Int])
    r.record("lookup", d.integer(forKey: "first"))
    d.removePersistentDomain(forName: name)
    r.record("removed", d.persistentDomain(forName: name) as? [String: Int])
}
