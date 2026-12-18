// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSUbiquitousKeyValueStore_longLong_round_trip(_ r: Recorder) {
    let s = NSUbiquitousKeyValueStore.default
    let key = "nashi.kvs.longLong_round_trip"
    s.removeObject(forKey: key)
    defer { s.removeObject(forKey: key) }
    s.set(Int64(9876543210), forKey: key)
    r.record("immediate", s.longLong(forKey: key))
    _ = s.synchronize()
    r.record("synchronized", s.longLong(forKey: key))
    ProbeRunLoop.run(for: 0.8)
    r.record("later", s.longLong(forKey: key))
}
