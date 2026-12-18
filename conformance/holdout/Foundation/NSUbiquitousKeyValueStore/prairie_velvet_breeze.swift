// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSUbiquitousKeyValueStore_prairie_velvet_breeze(_ r: Recorder) {
    let s = NSUbiquitousKeyValueStore.default
    let key = "nashi.kvs.prairie_velvet_breeze"
    s.removeObject(forKey: key)
    defer { s.removeObject(forKey: key) }
    s.set((["x", "y", "z"] as [Any]), forKey: key)
    r.record("immediate", s.array(forKey: key) as? [String])
    _ = s.synchronize()
    r.record("synchronized", s.array(forKey: key) as? [String])
    ProbeRunLoop.run(for: 0.8)
    r.record("later", s.array(forKey: key) as? [String])
}
