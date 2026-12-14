// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_UserDefaults_compile_sizeLimitExceededNotification(_ r: Recorder) {
    let member: () -> NSNotification.Name = { UserDefaults.sizeLimitExceededNotification }
    _ = member
    r.record("compiled", true)
}
