// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSUbiquitousKeyValueStore_array_removal(_ r: Recorder) {
    let s = NSUbiquitousKeyValueStore.default
    let key = "nashi.kvs.array_removal"
    s.removeObject(forKey: key)
    defer { s.removeObject(forKey: key) }
    s.set((["a", "b"] as [Any]), forKey: key)
    s.removeObject(forKey: key)
    r.record("removed", s.array(forKey: key) as? [String])
}
