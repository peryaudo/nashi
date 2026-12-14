// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_UserDefaults_registration_removal(_ r: Recorder) {
    let d = UserDefaults.standard
    let key = "nashi.defaults.registration-removal"
    let originalRegistration = d.volatileDomain(forName: UserDefaults.registrationDomain)
    defer { d.register(defaults: originalRegistration) }
    d.register(defaults: [key: "registered"])
    d.removeVolatileDomain(forName: UserDefaults.registrationDomain)
    r.record("lookup", d.string(forKey: key))
    r.record("domain", d.volatileDomain(forName: UserDefaults.registrationDomain)[key] as? String)
}
