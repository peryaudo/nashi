// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_UserDefaults_reset_standard(_ r: Recorder) {
    let d = UserDefaults.standard
    let key = "nashi.defaults.reset.written"
    let fallback = "nashi.defaults.reset.registered"
    let originalRegistration = d.volatileDomain(forName: UserDefaults.registrationDomain)
    defer {
        d.removeObject(forKey: key)
        d.removeVolatileDomain(forName: UserDefaults.registrationDomain)
        d.register(defaults: originalRegistration)
    }
    d.set("written", forKey: key)
    d.register(defaults: [fallback: "registered"])
    UserDefaults.resetStandardUserDefaults()
    r.record("same", UserDefaults.standard === d)
    r.record("written", UserDefaults.standard.string(forKey: key))
    r.record("registered", UserDefaults.standard.string(forKey: fallback))
}
