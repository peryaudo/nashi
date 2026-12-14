// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_UserDefaults_compile_removePersistentDomain(_ r: Recorder) {
    let member: (UserDefaults) -> (String) -> Void = UserDefaults.removePersistentDomain(forName:)
    _ = member
    r.record("compiled", true)
}
