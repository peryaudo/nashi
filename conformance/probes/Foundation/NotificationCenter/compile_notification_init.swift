// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NotificationCenter_compile_notification_init(_ r: Recorder) {
    let f: (Notification.Name, Any?, [AnyHashable: Any]?) -> Notification = Notification.init(name:object:userInfo:)
    _ = f
    r.record("compiled", true)
}
