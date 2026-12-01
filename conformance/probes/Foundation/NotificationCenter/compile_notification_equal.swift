// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NotificationCenter_compile_notification_equal(_ r: Recorder) {
    let f: (Notification, Notification) -> Bool = (==)
    _ = f
    r.record("compiled", true)
}
