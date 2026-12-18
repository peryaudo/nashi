// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

private final class KVSLog_quota_data_1048577: @unchecked Sendable {
    private let lock = NSLock()
    private var events: [[String: Any]] = []

    func append(_ note: Notification, store: ObjectIdentifier) {
        lock.lock()
        defer { lock.unlock() }
        let sender = (note.object as? NSUbiquitousKeyValueStore).map(ObjectIdentifier.init)
        let reason = note.userInfo?[NSUbiquitousKeyValueStoreChangeReasonKey] as? Int
        let keys = note.userInfo?[NSUbiquitousKeyValueStoreChangedKeysKey] as? [String]
        events.append([
            "store": sender == store,
            "reason": (reason as Any?) ?? NSNull(),
            "keys": (keys?.sorted() as Any?) ?? NSNull()
        ])
    }

    func take() -> [[String: Any]] {
        lock.lock()
        defer { lock.unlock() }
        let result = events
        events.removeAll()
        return result
    }
}

func probe_Foundation_NSUbiquitousKeyValueStore_quota_data_1048577(_ r: Recorder) {
    let s = NSUbiquitousKeyValueStore.default
    let center = NotificationCenter.default
    let id = ObjectIdentifier(s)
    let log = KVSLog_quota_data_1048577()
    let token = center.addObserver(forName: NSUbiquitousKeyValueStore.didChangeExternallyNotification,
                                   object: nil, queue: nil) { note in
        log.append(note, store: id)
    }
    let key = "nashi.kvs.quota_data_1048577"
    defer {
        center.removeObserver(token)
        s.removeObject(forKey: key)
    }
    s.removeObject(forKey: key)
    s.set(Data([7]), forKey: key)
    _ = log.take()
    s.set(Data(repeating: 11, count: 1048577), forKey: key)
    r.record("immediate", s.data(forKey: key)?.count)
    r.record("sync", s.synchronize())
    ProbeRunLoop.run(for: 0.6)
    r.record("later", s.data(forKey: key)?.count)
    r.record("posts", log.take())
}
