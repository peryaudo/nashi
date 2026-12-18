// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSUbiquitousKeyValueStore_quota_replace_at_capacity(_ r: Recorder) {
    let store = NSUbiquitousKeyValueStore.default
    let keys = (0..<1024).map { "nashi.kvs.capacity." + String($0) }
    for key in keys { store.removeObject(forKey: key) }
    defer {
        for key in keys { store.removeObject(forKey: key) }
    }

    for key in keys { store.set(Int64(1), forKey: key) }
    r.record("before", keys.filter { store.object(forKey: $0) != nil }.count)
    store.set(Int64(42), forKey: keys[0])
    r.record("replacement", store.longLong(forKey: keys[0]))
    r.record("after", keys.filter { store.object(forKey: $0) != nil }.count)
}
