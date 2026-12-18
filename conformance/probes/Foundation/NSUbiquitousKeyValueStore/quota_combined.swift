// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

private final class KVSLog_quota_combined: @unchecked Sendable {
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

func probe_Foundation_NSUbiquitousKeyValueStore_quota_combined(_ r: Recorder) {
    let s = NSUbiquitousKeyValueStore.default
    let center = NotificationCenter.default
    let id = ObjectIdentifier(s)
    let log = KVSLog_quota_combined()
    let token = center.addObserver(forName: NSUbiquitousKeyValueStore.didChangeExternallyNotification,
                                   object: nil, queue: nil) { note in
        log.append(note, store: id)
    }
    let a = "nashi.kvs.quota.a"
    let b = "nashi.kvs.quota.b"
    defer {
        center.removeObserver(token)
        s.removeObject(forKey: a)
        s.removeObject(forKey: b)
    }
    s.removeObject(forKey: a)
    s.removeObject(forKey: b)
    s.set(Data(repeating: 1, count: 600000), forKey: a)
    r.record("first", s.data(forKey: a)?.count)
    s.set(Data([7]), forKey: b)
    s.set(Data(repeating: 2, count: 600000), forKey: b)
    r.record("second", s.data(forKey: b)?.count)
    r.record("sync", s.synchronize())
    ProbeRunLoop.run(for: 0.6)
    r.record("laterFirst", s.data(forKey: a)?.count)
    r.record("laterSecond", s.data(forKey: b)?.count)
    r.record("posts", log.take())
}
