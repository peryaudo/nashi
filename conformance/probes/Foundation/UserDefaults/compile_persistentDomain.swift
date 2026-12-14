// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_UserDefaults_compile_persistentDomain(_ r: Recorder) {
    let member: (UserDefaults) -> (String) -> [String : Any]? = UserDefaults.persistentDomain(forName:)
    _ = member
    r.record("compiled", true)
}
