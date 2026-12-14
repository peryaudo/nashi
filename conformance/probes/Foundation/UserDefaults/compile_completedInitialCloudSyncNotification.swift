// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_UserDefaults_compile_completedInitialCloudSyncNotification(_ r: Recorder) {
    let member: () -> NSNotification.Name = { UserDefaults.completedInitialCloudSyncNotification }
    _ = member
    r.record("compiled", true)
}
