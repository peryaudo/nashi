// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSUbiquitousKeyValueStore_lunar_canyon_echo(_ r: Recorder) {
    let s = NSUbiquitousKeyValueStore.default
    let key = "nashi.kvs.lunar_canyon_echo"
    s.removeObject(forKey: key)
    defer { s.removeObject(forKey: key) }
    let before = s.dictionaryRepresentation
    s.set("alpha", forKey: key)
    let first = s.dictionaryRepresentation
    s.set("beta", forKey: key)
    r.record("before", before[key] as? String)
    r.record("alpha", first[key] as? String)
    r.record("beta", s.dictionaryRepresentation[key] as? String)
    s.removeObject(forKey: key)
    r.record("removed", s.dictionaryRepresentation[key] as? String)
}
