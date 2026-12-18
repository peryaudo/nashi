// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

private final class KVSLog_quota_key_count: @unchecked Sendable {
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

func probe_Foundation_NSUbiquitousKeyValueStore_quota_key_count(_ r: Recorder) {
    let s = NSUbiquitousKeyValueStore.default
    let center = NotificationCenter.default
    let id = ObjectIdentifier(s)
    let log = KVSLog_quota_key_count()
    let token = center.addObserver(forName: NSUbiquitousKeyValueStore.didChangeExternallyNotification,
                                   object: nil, queue: nil) { note in
        log.append(note, store: id)
    }
    let keys = (0...1024).map { "nashi.kvs.quota.count." + String($0) }
    defer {
        center.removeObserver(token)
        for key in keys { s.removeObject(forKey: key) }
    }
    for key in keys { s.removeObject(forKey: key) }
    for key in keys.dropLast() { s.set(true, forKey: key) }
    r.record("first1024", keys.dropLast().filter { s.object(forKey: $0) != nil }.count)
    let last = keys[1024]
    s.set(true, forKey: last)
    r.record("last", s.object(forKey: last) != nil)
    r.record("sync", s.synchronize())
    ProbeRunLoop.run(for: 0.4)
    r.record("laterLast", s.object(forKey: last) != nil)
    r.record("posts", log.take())
}
