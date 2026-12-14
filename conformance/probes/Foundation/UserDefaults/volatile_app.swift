// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_UserDefaults_volatile_app(_ r: Recorder) {
    guard let domain = Bundle.main.bundleIdentifier else {
        r.record("bundleIdentifierAvailable", false)
        return
    }
    r.record("domain", UserDefaults.standard.volatileDomain(forName: domain))
}
