// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSUbiquitousKeyValueStore_pebble_crimson_brook(_ r: Recorder) {
    let s = NSUbiquitousKeyValueStore.default
    let key = "nashi.kvs.pebble_crimson_brook"
    s.removeObject(forKey: key)
    defer { s.removeObject(forKey: key) }
    s.set(String("café"), forKey: key)
    r.record("immediate", s.string(forKey: key))
    _ = s.synchronize()
    r.record("synchronized", s.string(forKey: key))
    ProbeRunLoop.run(for: 0.8)
    r.record("later", s.string(forKey: key))
}
