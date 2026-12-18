// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSUbiquitousKeyValueStore_synchronize_states(_ r: Recorder) {
    let s = NSUbiquitousKeyValueStore.default
    let key = "nashi.kvs.synchronize_states"
    s.removeObject(forKey: key)
    defer { s.removeObject(forKey: key) }
    r.record("clean", s.synchronize())
    s.set("value", forKey: key)
    r.record("written", s.synchronize())
    r.record("repeated", s.synchronize())
    s.removeObject(forKey: key)
    r.record("removed", s.synchronize())
}
