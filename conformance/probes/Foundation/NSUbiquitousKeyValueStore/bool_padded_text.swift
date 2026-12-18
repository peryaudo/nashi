// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSUbiquitousKeyValueStore_bool_padded_text(_ r: Recorder) {
    let store = NSUbiquitousKeyValueStore.default
    let key = "nashi.kvs.bool_padded_text"
    store.removeObject(forKey: key)
    defer { store.removeObject(forKey: key) }

    let inputs = ["YES", " YES", "YES ", " YES ", "true", "\ttrue\n", "1", " 1 "]
    for (index, input) in inputs.enumerated() {
        store.set(input, forKey: key)
        r.record(String(index), store.bool(forKey: key))
    }
}
