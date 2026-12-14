// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_UserDefaults_compile_stringArray(_ r: Recorder) {
    let member: (UserDefaults) -> (String) -> [String]? = UserDefaults.stringArray(forKey:)
    _ = member
    r.record("compiled", true)
}
