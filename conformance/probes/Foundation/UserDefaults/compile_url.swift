// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_UserDefaults_compile_url(_ r: Recorder) {
    let member: (UserDefaults) -> (String) -> URL? = UserDefaults.url(forKey:)
    _ = member
    r.record("compiled", true)
}
