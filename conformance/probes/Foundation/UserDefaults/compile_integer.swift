// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_UserDefaults_compile_integer(_ r: Recorder) {
    let member: (UserDefaults) -> (String) -> Int = UserDefaults.integer(forKey:)
    _ = member
    r.record("compiled", true)
}
