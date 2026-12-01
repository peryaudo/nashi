// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NotificationCenter_compile_typealias_Notification_Name(_ r: Recorder) {
    let type: NSNotification.Name.Type = Notification.Name.self
    _ = type
    r.record("compiled", true)
}
