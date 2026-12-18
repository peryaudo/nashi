// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSUbiquitousKeyValueStore_bool_boundary(_ r: Recorder) {
    let s = NSUbiquitousKeyValueStore.default
    let key = "nashi.kvs.bool_boundary"
    s.removeObject(forKey: key)
    defer { s.removeObject(forKey: key) }
    s.set(false, forKey: key)
    r.record("boundary", s.bool(forKey: key))
}
