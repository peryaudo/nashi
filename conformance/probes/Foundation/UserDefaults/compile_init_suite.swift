// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_UserDefaults_compile_init_suite(_ r: Recorder) {
    let member: (String?) -> UserDefaults? = UserDefaults.init(suiteName:)
    _ = member
    r.record("compiled", true)
}
