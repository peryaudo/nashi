// SPDX-License-Identifier: Apache-2.0
// T3: the raw values of the two notification names.
import Foundation
import ProbeKit

func probe_Foundation_ProcessInfo_t3_notification_names(_ r: Recorder) {
    r.record("thermal", ProcessInfo.thermalStateDidChangeNotification.rawValue)
    r.record("power", Notification.Name.NSProcessInfoPowerStateDidChange.rawValue)
}
