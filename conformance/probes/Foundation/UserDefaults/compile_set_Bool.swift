// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_UserDefaults_compile_set_Bool(_ r: Recorder) {
    let member: (UserDefaults) -> (Bool, String) -> Void = UserDefaults.set(_:forKey:)
    _ = member
    r.record("compiled", true)
}
