// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSUbiquitousKeyValueStore_quota_data_1000001(_ r: Recorder) {
    let store = NSUbiquitousKeyValueStore.default
    let key = "nashi.kvs.quota_data_1000001"
    store.removeObject(forKey: key)
    defer { store.removeObject(forKey: key) }

    store.set(Data([7]), forKey: key)
    store.set(Data(repeating: 11, count: 1_000_001), forKey: key)
    r.record("length", store.data(forKey: key)?.count)
    r.record("sync", store.synchronize())
}
