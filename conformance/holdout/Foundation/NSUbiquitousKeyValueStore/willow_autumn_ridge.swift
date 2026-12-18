// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSUbiquitousKeyValueStore_willow_autumn_ridge(_ r: Recorder) {
    let s = NSUbiquitousKeyValueStore.default
    let key = "nashi.kvs.willow_autumn_ridge"
    s.removeObject(forKey: key)
    defer { s.removeObject(forKey: key) }
    s.set(Int64(-987654321), forKey: key)
    r.record("immediate", s.longLong(forKey: key))
    _ = s.synchronize()
    r.record("synchronized", s.longLong(forKey: key))
    ProbeRunLoop.run(for: 0.8)
    r.record("later", s.longLong(forKey: key))
}
