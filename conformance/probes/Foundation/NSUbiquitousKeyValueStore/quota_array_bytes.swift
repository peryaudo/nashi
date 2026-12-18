// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSUbiquitousKeyValueStore_quota_array_bytes(_ r: Recorder) {
    let store = NSUbiquitousKeyValueStore.default
    let key = "nashi.kvs.quota_array_bytes"
    store.removeObject(forKey: key)
    defer { store.removeObject(forKey: key) }

    let half = Data(repeating: 5, count: 524_288)
    store.set([half, half] as [Any], forKey: key)
    r.record("atLimit", (store.array(forKey: key) as? [Data])?.map { $0.count })
    store.set([half, half, Data([6])] as [Any], forKey: key)
    r.record("afterExcess", (store.array(forKey: key) as? [Data])?.map { $0.count })
}
