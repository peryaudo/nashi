// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_UserDefaults_suite_init_global(_ r: Recorder) {
    let name = UserDefaults.globalDomain
    let first = UserDefaults(suiteName: name)
    let second = UserDefaults(suiteName: name)
    r.record("firstExists", first != nil)
    r.record("secondExists", second != nil)
}
