// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_UserDefaults_compile_dictionaryRepresentation(_ r: Recorder) {
    let member: (UserDefaults) -> () -> [String : Any] = UserDefaults.dictionaryRepresentation
    _ = member
    r.record("compiled", true)
}
