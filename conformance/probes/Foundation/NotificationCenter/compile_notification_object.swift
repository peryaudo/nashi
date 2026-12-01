// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NotificationCenter_compile_notification_object(_ r: Recorder) {
    let path: WritableKeyPath<Notification, Any?> = \Notification.object
    _ = path
    r.record("compiled", true)
}
