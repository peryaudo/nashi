// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSUbiquitousKeyValueStore_default_identity(_ r: Recorder) {
    let s = NSUbiquitousKeyValueStore.default
    let key = "nashi.kvs.default_identity"
    s.removeObject(forKey: key)
    defer { s.removeObject(forKey: key) }
    let other = NSUbiquitousKeyValueStore.default
    r.record("same", s === other)
    r.record("class", NSStringFromClass(type(of: s)))
    s.set("shared", forKey: key)
    r.record("shared", other.string(forKey: key))
}
