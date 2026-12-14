// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_UserDefaults_compile_persistentDomainNames(_ r: Recorder) {
    let member: (UserDefaults) -> () -> [Any] = UserDefaults.persistentDomainNames
    _ = member
    r.record("compiled", true)
}
