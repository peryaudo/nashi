// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NotificationCenter_compile_notification_hash_into(_ r: Recorder) {
    func feed<T: Hashable>(_ value: T, _ hasher: inout Hasher) { value.hash(into: &hasher) }
    let f: (Notification, inout Hasher) -> Void = feed
    _ = f
    r.record("compiled", true)
}
