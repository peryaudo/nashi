// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NotificationCenter_compile_notification_debugDescription(_ r: Recorder) {
    func text<T: CustomDebugStringConvertible>(_ value: T) -> String { value.debugDescription }
    let f: (Notification) -> String = text
    let path: KeyPath<Notification, String> = \Notification.debugDescription
    _ = f
    _ = path
    r.record("compiled", true)
}
