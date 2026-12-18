// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSUbiquitousKeyValueStore_lantern_copper_meadow(_ r: Recorder) {
    let s = NSUbiquitousKeyValueStore.default
    let key = "nashi.kvs.lantern_copper_meadow"
    s.removeObject(forKey: key)
    defer { s.removeObject(forKey: key) }
    s.set(true, forKey: key)
    r.record("immediate", s.bool(forKey: key))
    _ = s.synchronize()
    r.record("synchronized", s.bool(forKey: key))
    ProbeRunLoop.run(for: 0.8)
    r.record("later", s.bool(forKey: key))
}
