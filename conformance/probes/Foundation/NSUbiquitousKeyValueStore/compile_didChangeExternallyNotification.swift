// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSUbiquitousKeyValueStore_compile_didChangeExternallyNotification(_ r: Recorder) {
    let member: () -> Notification.Name = { NSUbiquitousKeyValueStore.didChangeExternallyNotification }
    _ = member
    r.record("compiled", true)
}
