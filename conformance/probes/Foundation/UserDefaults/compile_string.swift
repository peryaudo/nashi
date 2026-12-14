// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_UserDefaults_compile_string(_ r: Recorder) {
    let member: (UserDefaults) -> (String) -> String? = UserDefaults.string(forKey:)
    _ = member
    r.record("compiled", true)
}
