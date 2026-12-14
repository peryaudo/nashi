// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_UserDefaults_compile_double(_ r: Recorder) {
    let member: (UserDefaults) -> (String) -> Double = UserDefaults.double(forKey:)
    _ = member
    r.record("compiled", true)
}
