// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_UserDefaults_compile_objectIsForced_inDomain(_ r: Recorder) {
    let member: (UserDefaults) -> (String, String) -> Bool = UserDefaults.objectIsForced(forKey:inDomain:)
    _ = member
    r.record("compiled", true)
}
