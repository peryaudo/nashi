// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NotificationCenter_compile_notification_customMirror(_ r: Recorder) {
    func mirror<T: CustomReflectable>(_ value: T) -> Mirror { value.customMirror }
    let f: (Notification) -> Mirror = mirror
    let path: KeyPath<Notification, Mirror> = \Notification.customMirror
    _ = f
    _ = path
    r.record("compiled", true)
}
