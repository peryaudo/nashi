// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_UserDefaults_persistent_replacement_synchronized(_ r: Recorder) {
    let name = "nashi.defaults.persistent-replacement-synchronized"
    let defaults = UserDefaults(suiteName: name)!
    defaults.removePersistentDomain(forName: name)
    _ = defaults.synchronize()
    r.record("beforeExists", defaults.persistentDomain(forName: name) != nil)

    defaults.setPersistentDomain(["retained": "before", "omitted": "old"], forName: name)
    _ = defaults.synchronize()
    let before = defaults.persistentDomain(forName: name)
    r.record("beforeRetained", before?["retained"] as? String)
    r.record("beforeOmitted", before?["omitted"] as? String)

    defaults.setPersistentDomain(["retained": "after"], forName: name)
    _ = defaults.synchronize()
    let after = defaults.persistentDomain(forName: name)
    r.record("afterRetained", after?["retained"] as? String)
    r.record("afterOmitted", after?["omitted"] as? String)
    r.record("lookupRetained", defaults.string(forKey: "retained"))
    r.record("lookupOmitted", defaults.string(forKey: "omitted"))

    defaults.removePersistentDomain(forName: name)
    _ = defaults.synchronize()
    r.record("removed", defaults.persistentDomain(forName: name) == nil)
}
