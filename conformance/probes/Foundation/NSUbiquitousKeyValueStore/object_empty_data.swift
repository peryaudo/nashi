// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSUbiquitousKeyValueStore_object_empty_data(_ r: Recorder) {
    let s = NSUbiquitousKeyValueStore.default
    let key = "nashi.kvs.object_empty_data"
    s.removeObject(forKey: key)
    defer { s.removeObject(forKey: key) }
    s.set(Data(), forKey: key)
    r.record("object", (s.object(forKey: key) as? Data).map { Array($0) })
    r.record("dictionary", (s.dictionaryRepresentation[key] as? Data).map { Array($0) })
}
