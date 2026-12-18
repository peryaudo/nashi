// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSUbiquitousKeyValueStore_notification_name(_ r: Recorder) {
    r.record("name", NSUbiquitousKeyValueStore.didChangeExternallyNotification.rawValue)
}
