// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_UserDefaults_value_completedInitialCloudSyncNotification(_ r: Recorder) {
    r.record("value", UserDefaults.completedInitialCloudSyncNotification.rawValue)
}
