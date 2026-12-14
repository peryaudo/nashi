// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_UserDefaults_compile_argumentDomain(_ r: Recorder) {
    let member: () -> String = { UserDefaults.argumentDomain }
    _ = member
    r.record("compiled", true)
}
