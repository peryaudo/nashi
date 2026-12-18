// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSUbiquitousKeyValueStore_harbor_silver_orbit(_ r: Recorder) {
    let s = NSUbiquitousKeyValueStore.default
    let key = "nashi.kvs.harbor_silver_orbit"
    s.removeObject(forKey: key)
    defer { s.removeObject(forKey: key) }
    s.set(Double(-14.25), forKey: key)
    r.record("immediate", String(s.double(forKey: key).bitPattern))
    _ = s.synchronize()
    r.record("synchronized", String(s.double(forKey: key).bitPattern))
    ProbeRunLoop.run(for: 0.8)
    r.record("later", String(s.double(forKey: key).bitPattern))
}
