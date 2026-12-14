// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_UserDefaults_dictionary_union(_ r: Recorder) {
    let d = UserDefaults.standard
    let name = "nashi.defaults.dictionary-union"
    let key = name + ".common"
    let suiteKey = name + ".suite-only"
    let registrationKey = name + ".registration-only"
    let s = UserDefaults(suiteName: name)!
    let originalRegistration = d.volatileDomain(forName: UserDefaults.registrationDomain)
    defer {
        d.removeObject(forKey: key)
        d.removeSuite(named: name)
        d.removeVolatileDomain(forName: UserDefaults.registrationDomain)
        d.register(defaults: originalRegistration)
        s.removePersistentDomain(forName: name)
    }
    d.register(defaults: [key: "registered", registrationKey: "fallback"])
    s.set("suite", forKey: key)
    s.set("other", forKey: suiteKey)
    d.addSuite(named: name)
    d.set("app", forKey: key)
    let representation = d.dictionaryRepresentation()
    r.record("overlap", representation[key] as? String)
    r.record("suiteOnly", representation[suiteKey] as? String)
    r.record("registrationOnly", representation[registrationKey] as? String)
    d.removeObject(forKey: key)
    r.record("afterRemoval", d.dictionaryRepresentation()[key] as? String)
}
