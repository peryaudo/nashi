// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_UserDefaults_registration_merge(_ r: Recorder) {
    let d = UserDefaults.standard
    let key = "nashi.defaults.registration-merge"
    let other = key + ".other"
    let app = Bundle.main.bundleIdentifier
    let originalRegistration = d.volatileDomain(forName: UserDefaults.registrationDomain)
    defer {
        d.removeObject(forKey: key)
        d.removeVolatileDomain(forName: UserDefaults.registrationDomain)
        d.register(defaults: originalRegistration)
    }
    d.register(defaults: [key: "24", other: "retained"])
    d.register(defaults: [key: "38"])
    r.record("object", d.object(forKey: key) as? String)
    r.record("other", d.string(forKey: other))
    r.record("integer", d.integer(forKey: key))
    r.record("dictionary", d.dictionaryRepresentation()[key] as? String)
    r.record("persistent", app.flatMap { d.persistentDomain(forName: $0)?[key] as? String })
    r.record("volatile", d.volatileDomain(forName: UserDefaults.registrationDomain)[key] as? String)
    d.set("written", forKey: key)
    r.record("shadowed", d.string(forKey: key))
    d.removeObject(forKey: key)
    r.record("revealed", d.string(forKey: key))
}
