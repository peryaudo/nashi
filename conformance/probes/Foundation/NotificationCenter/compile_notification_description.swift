// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NotificationCenter_compile_notification_description(_ r: Recorder) {
    func text<T: CustomStringConvertible>(_ value: T) -> String { value.description }
    let f: (Notification) -> String = text
    let path: KeyPath<Notification, String> = \Notification.description
    _ = f
    _ = path
    r.record("compiled", true)
}
