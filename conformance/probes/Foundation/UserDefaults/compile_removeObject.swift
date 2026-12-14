// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_UserDefaults_compile_removeObject(_ r: Recorder) {
    let member: (UserDefaults) -> (String) -> Void = UserDefaults.removeObject(forKey:)
    _ = member
    r.record("compiled", true)
}
