// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_UserDefaults_argument_domain_precedence_variant(_ r: Recorder) {
    let name = "nashi.defaults.argument-domain-precedence-variant"
    let key = name + ".count"
    let defaults = UserDefaults(suiteName: name)!
    let domain = UserDefaults.argumentDomain
    let original = defaults.volatileDomain(forName: domain)
    defer {
        defaults.setVolatileDomain(original, forName: domain)
        defaults.removePersistentDomain(forName: name)
    }

    defaults.set(17, forKey: key)
    var arguments = original
    arguments[key] = "29"
    defaults.setVolatileDomain(arguments, forName: domain)
    r.record("argumentEntry", defaults.volatileDomain(forName: domain)[key] as? String)
    r.record("withArgument", defaults.integer(forKey: key))
    defaults.setVolatileDomain(original, forName: domain)
    r.record("afterRestoringArguments", defaults.integer(forKey: key))
}
