// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSUbiquitousKeyValueStore_array_boundary(_ r: Recorder) {
    let s = NSUbiquitousKeyValueStore.default
    let key = "nashi.kvs.array_boundary"
    s.removeObject(forKey: key)
    defer { s.removeObject(forKey: key) }
    s.set(([] as [Any]), forKey: key)
    r.record("boundary", s.array(forKey: key) as? [String])
}
