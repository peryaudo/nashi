// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSUbiquitousKeyValueStore_object_round_trip(_ r: Recorder) {
    let s = NSUbiquitousKeyValueStore.default
    let key = "nashi.kvs.object_round_trip"
    s.removeObject(forKey: key)
    defer { s.removeObject(forKey: key) }
    s.set(("payload" as Any?), forKey: key)
    r.record("immediate", s.object(forKey: key) as? String)
    _ = s.synchronize()
    r.record("synchronized", s.object(forKey: key) as? String)
    ProbeRunLoop.run(for: 0.8)
    r.record("later", s.object(forKey: key) as? String)
}
