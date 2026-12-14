// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_UserDefaults_persistent_replacement_variant(_ r: Recorder) {
    let name = "nashi.defaults.persistent-variant"
    let d = UserDefaults(suiteName: name)!
    defer { d.removePersistentDomain(forName: name) }
    r.record("before", d.persistentDomain(forName: name))
    d.setPersistentDomain(["first": 15, "old": 0], forName: name)
    r.record("domain", d.persistentDomain(forName: name))
    d.setPersistentDomain(["first": 21], forName: name)
    r.record("replacement", d.persistentDomain(forName: name))
    r.record("lookup", d.integer(forKey: "first"))
    d.removePersistentDomain(forName: name)
    r.record("removed", d.persistentDomain(forName: name))
}
