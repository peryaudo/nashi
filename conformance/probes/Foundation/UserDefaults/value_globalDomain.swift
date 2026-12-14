// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_UserDefaults_value_globalDomain(_ r: Recorder) {
    r.record("value", UserDefaults.globalDomain)
}
