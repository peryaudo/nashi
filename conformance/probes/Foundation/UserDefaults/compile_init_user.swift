// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_UserDefaults_compile_init_user(_ r: Recorder) {
    let member: (String) -> UserDefaults? = UserDefaults.init(user:)
    _ = member
    r.record("compiled", true)
}
