// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_UserDefaults_any_nil(_ r: Recorder) {
    let d = UserDefaults.standard
    let key = "nashi.defaults.any-nil"
    let originalRegistration = d.volatileDomain(forName: UserDefaults.registrationDomain)
    defer {
        d.removeObject(forKey: key)
        d.removeVolatileDomain(forName: UserDefaults.registrationDomain)
        d.register(defaults: originalRegistration)
    }
    d.set("written" as Any, forKey: key)
    d.set(nil as Any?, forKey: key)
    r.record("removed", d.object(forKey: key) == nil)
    d.register(defaults: [key: "fallback"])
    d.set("written" as Any, forKey: key)
    d.set(nil as Any?, forKey: key)
    r.record("fallback", d.string(forKey: key))
}
