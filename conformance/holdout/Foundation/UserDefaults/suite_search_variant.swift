// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_UserDefaults_suite_search_variant(_ r: Recorder) {
    let d = UserDefaults.standard
    let first = "nashi.defaults.suite-variant.first"
    let second = "nashi.defaults.suite-variant.second"
    let key = "nashi.defaults.suite-variant.key"
    let app = Bundle.main.bundleIdentifier!
    let firstDefaults = UserDefaults(suiteName: first)!
    let secondDefaults = UserDefaults(suiteName: second)!
    defer {
        d.removeSuite(named: first)
        d.removeSuite(named: second)
        d.removeObject(forKey: key)
        firstDefaults.removePersistentDomain(forName: first)
        secondDefaults.removePersistentDomain(forName: second)
    }
    firstDefaults.set("alpha", forKey: key)
    secondDefaults.set("beta", forKey: key)
    r.record("beforeAdding", d.string(forKey: key))
    d.addSuite(named: first)
    r.record("firstAdded", d.string(forKey: key))
    d.addSuite(named: second)
    r.record("bothAdded", d.string(forKey: key))
    d.set("app", forKey: key)
    r.record("appWins", d.string(forKey: key))
    r.record("appDomain", d.persistentDomain(forName: app)?[key] as? String)
    r.record("suiteUnchanged", firstDefaults.string(forKey: key))
    d.removeObject(forKey: key)
    d.removeSuite(named: first)
    r.record("secondWins", d.string(forKey: key))
    d.removeSuite(named: second)
    r.record("afterRemoving", d.string(forKey: key))
}
