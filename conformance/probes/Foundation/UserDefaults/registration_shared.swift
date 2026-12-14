// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_UserDefaults_registration_shared(_ r: Recorder) {
    let d = UserDefaults(suiteName: "nashi.defaults.registration-shared")!
    let key = "nashi.defaults.registration-shared.key"
    let originalRegistration = d.volatileDomain(forName: UserDefaults.registrationDomain)
    defer {
        d.removeVolatileDomain(forName: UserDefaults.registrationDomain)
        d.register(defaults: originalRegistration)
    }
    d.register(defaults: [key: "shared"])
    r.record("standard", UserDefaults.standard.string(forKey: key))
}
