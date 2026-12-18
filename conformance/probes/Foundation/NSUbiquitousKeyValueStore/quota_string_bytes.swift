// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSUbiquitousKeyValueStore_quota_string_bytes(_ r: Recorder) {
    let store = NSUbiquitousKeyValueStore.default
    let key = "nashi.kvs.quota_string_bytes"
    store.removeObject(forKey: key)
    defer { store.removeObject(forKey: key) }

    store.set(String(repeating: "é", count: 524_288), forKey: key)
    r.record("atLimit", store.string(forKey: key)?.utf8.count)
    store.set(String(repeating: "é", count: 524_289), forKey: key)
    r.record("afterExcess", store.string(forKey: key)?.utf8.count)
}
