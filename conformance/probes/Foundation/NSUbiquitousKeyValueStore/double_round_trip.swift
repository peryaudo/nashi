// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSUbiquitousKeyValueStore_double_round_trip(_ r: Recorder) {
    let s = NSUbiquitousKeyValueStore.default
    let key = "nashi.kvs.double_round_trip"
    s.removeObject(forKey: key)
    defer { s.removeObject(forKey: key) }
    s.set(Double(3.125), forKey: key)
    r.record("immediate", String(s.double(forKey: key).bitPattern))
    _ = s.synchronize()
    r.record("synchronized", String(s.double(forKey: key).bitPattern))
    ProbeRunLoop.run(for: 0.8)
    r.record("later", String(s.double(forKey: key).bitPattern))
}
