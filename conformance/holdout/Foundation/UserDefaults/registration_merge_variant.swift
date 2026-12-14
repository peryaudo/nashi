// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_UserDefaults_registration_merge_variant(_ r: Recorder) {
    let d = UserDefaults.standard
    let key = "nashi.defaults.registration-variant"
    let other = key + ".other"
    let app = Bundle.main.bundleIdentifier!
    let originalRegistration = d.volatileDomain(forName: UserDefaults.registrationDomain)
    defer {
        d.removeObject(forKey: key)
        d.removeVolatileDomain(forName: UserDefaults.registrationDomain)
        d.register(defaults: originalRegistration)
    }
    d.register(defaults: [key: "71", other: "retained"])
    d.register(defaults: [key: "86"])
    r.record("object", d.object(forKey: key) as? String)
    r.record("other", d.string(forKey: other))
    r.record("integer", d.integer(forKey: key))
    r.record("dictionary", d.dictionaryRepresentation()[key] as? String)
    r.record("persistent", d.persistentDomain(forName: app)?[key] as? String)
    r.record("volatile", d.volatileDomain(forName: UserDefaults.registrationDomain)[key] as? String)
    d.set("written", forKey: key)
    r.record("shadowed", d.string(forKey: key))
    d.removeObject(forKey: key)
    r.record("revealed", d.string(forKey: key))
}
