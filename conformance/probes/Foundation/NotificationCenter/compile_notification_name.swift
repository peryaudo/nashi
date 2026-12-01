// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NotificationCenter_compile_notification_name(_ r: Recorder) {
    let path: WritableKeyPath<Notification, Notification.Name> = \Notification.name
    _ = path
    r.record("compiled", true)
}
