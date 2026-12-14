// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_UserDefaults_compile_data(_ r: Recorder) {
    let member: (UserDefaults) -> (String) -> Data? = UserDefaults.data(forKey:)
    _ = member
    r.record("compiled", true)
}
