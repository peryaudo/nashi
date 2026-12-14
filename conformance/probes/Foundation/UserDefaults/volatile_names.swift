// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_UserDefaults_volatile_names(_ r: Recorder) {
    let suite = UserDefaults(suiteName: "nashi.defaults.volatile-names")!
    r.record("standard", UserDefaults.standard.volatileDomainNames)
    r.record("default", UserDefaults().volatileDomainNames)
    r.record("suite", suite.volatileDomainNames)
}
