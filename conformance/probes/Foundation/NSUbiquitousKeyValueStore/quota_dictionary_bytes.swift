// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSUbiquitousKeyValueStore_quota_dictionary_bytes(_ r: Recorder) {
    let store = NSUbiquitousKeyValueStore.default
    let key = "nashi.kvs.quota_dictionary_bytes"
    store.removeObject(forKey: key)
    defer { store.removeObject(forKey: key) }

    store.set(["é": Data(repeating: 3, count: 1_048_574)] as [String: Any], forKey: key)
    r.record("atLimit", (store.dictionary(forKey: key)?["é"] as? Data)?.count)
    store.set(["é": Data(repeating: 3, count: 1_048_575)] as [String: Any], forKey: key)
    r.record("afterExcess", (store.dictionary(forKey: key)?["é"] as? Data)?.count)
}
