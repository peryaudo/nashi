// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_UserDefaults_compile_persistentDomainNames(_ r: Recorder) {
    // Use the supported lookup by name for a suite whose name is known.
    let name = "nashi.defaults.named-domain-lookup"
    let defaults = UserDefaults(suiteName: name)!
    defer { defaults.removePersistentDomain(forName: name) }
    defaults.setPersistentDomain(["value": "stored"], forName: name)
    r.record("value", defaults.persistentDomain(forName: name)?["value"] as? String)
}
