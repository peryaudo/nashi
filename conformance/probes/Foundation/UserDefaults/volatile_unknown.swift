// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_UserDefaults_volatile_unknown(_ r: Recorder) {
    let d = UserDefaults.standard
    r.record("domain", d.volatileDomain(forName: "nashi.defaults.unknown-volatile"))
}
