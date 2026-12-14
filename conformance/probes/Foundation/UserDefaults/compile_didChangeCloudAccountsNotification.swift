// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_UserDefaults_compile_didChangeCloudAccountsNotification(_ r: Recorder) {
    let member: () -> NSNotification.Name = { UserDefaults.didChangeCloudAccountsNotification }
    _ = member
    r.record("compiled", true)
}
