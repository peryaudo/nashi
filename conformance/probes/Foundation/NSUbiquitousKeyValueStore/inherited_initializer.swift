// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSUbiquitousKeyValueStore_inherited_initializer(_ r: Recorder) {
    let s = NSUbiquitousKeyValueStore.default
    let key = "nashi.kvs.inherited_initializer"
    s.removeObject(forKey: key)
    defer { s.removeObject(forKey: key) }
    let other = NSUbiquitousKeyValueStore()
    defer { other.removeObject(forKey: key) }
    r.record("same", s === other)
    s.set("default", forKey: key)
    r.record("fromDefault", other.string(forKey: key))
    other.set("other", forKey: key)
    r.record("fromOther", s.string(forKey: key))
}
