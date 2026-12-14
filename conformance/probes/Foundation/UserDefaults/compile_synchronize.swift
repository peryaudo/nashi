// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_UserDefaults_compile_synchronize(_ r: Recorder) {
    let member: (UserDefaults) -> () -> Bool = UserDefaults.synchronize
    _ = member
    r.record("compiled", true)
}
