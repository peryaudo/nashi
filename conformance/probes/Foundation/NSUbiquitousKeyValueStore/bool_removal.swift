// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSUbiquitousKeyValueStore_bool_removal(_ r: Recorder) {
    let s = NSUbiquitousKeyValueStore.default
    let key = "nashi.kvs.bool_removal"
    s.removeObject(forKey: key)
    defer { s.removeObject(forKey: key) }
    s.set(true, forKey: key)
    s.removeObject(forKey: key)
    r.record("removed", s.bool(forKey: key))
}
