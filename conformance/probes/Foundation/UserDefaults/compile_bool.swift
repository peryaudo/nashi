// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_UserDefaults_compile_bool(_ r: Recorder) {
    let member: (UserDefaults) -> (String) -> Bool = UserDefaults.bool(forKey:)
    _ = member
    r.record("compiled", true)
}
