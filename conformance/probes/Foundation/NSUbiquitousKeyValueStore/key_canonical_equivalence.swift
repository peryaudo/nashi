// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSUbiquitousKeyValueStore_key_canonical_equivalence(_ r: Recorder) {
    let store = NSUbiquitousKeyValueStore.default
    let composed = "nashi.kvs.canonical.é"
    let decomposed = "nashi.kvs.canonical.e\u{301}"
    store.removeObject(forKey: composed)
    store.removeObject(forKey: decomposed)
    defer {
        store.removeObject(forKey: composed)
        store.removeObject(forKey: decomposed)
    }

    store.set(Int64(17), forKey: composed)
    r.record("decomposedAfterFirst", store.longLong(forKey: decomposed))
    store.set(Int64(42), forKey: decomposed)
    r.record("composedAfterSecond", store.longLong(forKey: composed))
    r.record("decomposedAfterSecond", store.longLong(forKey: decomposed))
    r.record("entries", store.dictionaryRepresentation.keys.filter { $0 == composed }.count)
}
