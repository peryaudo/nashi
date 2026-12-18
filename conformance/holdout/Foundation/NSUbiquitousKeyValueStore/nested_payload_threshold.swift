// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSUbiquitousKeyValueStore_nested_payload_threshold(_ r: Recorder) {
    let store = NSUbiquitousKeyValueStore.default
    let key = "nashi.kvs.nested_payload_threshold"
    store.removeObject(forKey: key)
    defer { store.removeObject(forKey: key) }

    store.set(["abc": Data(repeating: 9, count: 1_048_573)] as [String: Any], forKey: key)
    r.record("atLimit", (store.dictionary(forKey: key)?["abc"] as? Data)?.count)
    store.set(["abc": Data(repeating: 9, count: 1_048_574)] as [String: Any], forKey: key)
    r.record("afterExcess", (store.dictionary(forKey: key)?["abc"] as? Data)?.count)
}
