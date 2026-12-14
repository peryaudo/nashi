// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_UserDefaults_compile_dictionary(_ r: Recorder) {
    let member: (UserDefaults) -> (String) -> [String : Any]? = UserDefaults.dictionary(forKey:)
    _ = member
    r.record("compiled", true)
}
