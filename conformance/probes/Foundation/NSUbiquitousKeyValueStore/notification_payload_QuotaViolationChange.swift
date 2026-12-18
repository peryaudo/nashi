// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSUbiquitousKeyValueStore_notification_payload_QuotaViolationChange(_ r: Recorder) {
    let note = Notification(name: NSUbiquitousKeyValueStore.didChangeExternallyNotification,
        object: NSUbiquitousKeyValueStore.default,
        userInfo: [NSUbiquitousKeyValueStoreChangeReasonKey: NSUbiquitousKeyValueStoreQuotaViolationChange,
                   NSUbiquitousKeyValueStoreChangedKeysKey: ["first", "second"]])
    r.record("reason", note.userInfo?[NSUbiquitousKeyValueStoreChangeReasonKey] as? Int)
    r.record("keys", note.userInfo?[NSUbiquitousKeyValueStoreChangedKeysKey] as? [String])
    r.record("name", note.name.rawValue)
}
