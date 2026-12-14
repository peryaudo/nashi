// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_UserDefaults_suite_search(_ r: Recorder) {
    let d = UserDefaults.standard
    let first = "nashi.defaults.suite-search.first"
    let second = "nashi.defaults.suite-search.second"
    let key = "nashi.defaults.suite-search.key"
    let app = Bundle.main.bundleIdentifier
    let firstDefaults = UserDefaults(suiteName: first)!
    let secondDefaults = UserDefaults(suiteName: second)!
    defer {
        d.removeSuite(named: first)
        d.removeSuite(named: second)
        d.removeObject(forKey: key)
        firstDefaults.removePersistentDomain(forName: first)
        secondDefaults.removePersistentDomain(forName: second)
    }
    firstDefaults.set("first", forKey: key)
    secondDefaults.set("second", forKey: key)
    r.record("beforeAdding", d.string(forKey: key))
    d.addSuite(named: first)
    r.record("firstAdded", d.string(forKey: key))
    d.addSuite(named: second)
    r.record("bothAdded", d.string(forKey: key))
    d.set("app", forKey: key)
    r.record("appWins", d.string(forKey: key))
    r.record("appDomain", app.flatMap { d.persistentDomain(forName: $0)?[key] as? String })
    r.record("suiteUnchanged", firstDefaults.string(forKey: key))
    d.removeObject(forKey: key)
    d.removeSuite(named: first)
    r.record("secondWins", d.string(forKey: key))
    d.removeSuite(named: second)
    r.record("afterRemoving", d.string(forKey: key))
}
