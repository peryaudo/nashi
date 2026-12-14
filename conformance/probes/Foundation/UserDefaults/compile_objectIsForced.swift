// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_UserDefaults_compile_objectIsForced(_ r: Recorder) {
    let member: (UserDefaults) -> (String) -> Bool = UserDefaults.objectIsForced(forKey:)
    _ = member
    r.record("compiled", true)
}
