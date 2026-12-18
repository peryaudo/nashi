// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSUbiquitousKeyValueStore_cedar_amber_horizon(_ r: Recorder) {
    let s = NSUbiquitousKeyValueStore.default
    let key = "nashi.kvs.cedar_amber_horizon"
    s.removeObject(forKey: key)
    defer { s.removeObject(forKey: key) }
    s.set((["x": "y"] as [String: Any]), forKey: key)
    r.record("immediate", s.dictionary(forKey: key) as? [String: String])
    _ = s.synchronize()
    r.record("synchronized", s.dictionary(forKey: key) as? [String: String])
    ProbeRunLoop.run(for: 0.8)
    r.record("later", s.dictionary(forKey: key) as? [String: String])
}
