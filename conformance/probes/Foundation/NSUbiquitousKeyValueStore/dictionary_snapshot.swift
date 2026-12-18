// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSUbiquitousKeyValueStore_dictionary_snapshot(_ r: Recorder) {
    let s = NSUbiquitousKeyValueStore.default
    let key = "nashi.kvs.dictionary_snapshot"
    s.removeObject(forKey: key)
    defer { s.removeObject(forKey: key) }
    let before = s.dictionaryRepresentation
    s.set("first", forKey: key)
    let first = s.dictionaryRepresentation
    s.set("second", forKey: key)
    r.record("before", before[key] as? String)
    r.record("first", first[key] as? String)
    r.record("second", s.dictionaryRepresentation[key] as? String)
    s.removeObject(forKey: key)
    r.record("removed", s.dictionaryRepresentation[key] as? String)
}
