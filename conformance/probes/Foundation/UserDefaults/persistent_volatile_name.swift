// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_UserDefaults_persistent_volatile_name(_ r: Recorder) {
    r.record("domain", UserDefaults.standard.persistentDomain(forName: UserDefaults.registrationDomain))
}
