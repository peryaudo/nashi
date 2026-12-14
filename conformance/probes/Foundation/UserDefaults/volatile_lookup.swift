// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_UserDefaults_volatile_lookup(_ r: Recorder) {
    let d = UserDefaults.standard
    let name = "nashi.defaults.volatile-lookup"
    let suite = name + ".suite"
    let key = name + ".key"
    let s = UserDefaults(suiteName: suite)!
    let originalRegistration = d.volatileDomain(forName: UserDefaults.registrationDomain)
    defer {
        d.removeVolatileDomain(forName: name)
        d.removeVolatileDomain(forName: UserDefaults.registrationDomain)
        d.register(defaults: originalRegistration)
        d.removeObject(forKey: key)
        d.removeSuite(named: suite)
        s.removePersistentDomain(forName: suite)
    }
    d.register(defaults: [key: "registered"])
    s.set("suite", forKey: key)
    d.addSuite(named: suite)
    d.set("app", forKey: key)
    d.setVolatileDomain([key: "volatile", "old": 1], forName: name)
    r.record("listed", d.volatileDomainNames.contains(name))
    r.record("allPresent", d.string(forKey: key))
    d.removeObject(forKey: key)
    r.record("appRemoved", d.string(forKey: key))
    d.removeSuite(named: suite)
    r.record("suiteRemoved", d.string(forKey: key))
    d.setVolatileDomain([key: "replacement"], forName: name)
    let replacement = d.volatileDomain(forName: name)
    r.record("contentKeys", replacement.keys.sorted())
    r.record("replacementValue", replacement[key] as? String)
    r.record("replacedLookup", d.string(forKey: key))
    d.removeVolatileDomain(forName: name)
    r.record("volatileRemoved", d.string(forKey: key))
}
