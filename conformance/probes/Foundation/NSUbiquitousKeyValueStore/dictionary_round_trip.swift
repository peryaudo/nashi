// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSUbiquitousKeyValueStore_dictionary_round_trip(_ r: Recorder) {
    let s = NSUbiquitousKeyValueStore.default
    let key = "nashi.kvs.dictionary_round_trip"
    s.removeObject(forKey: key)
    defer { s.removeObject(forKey: key) }
    s.set((["a": "b"] as [String: Any]), forKey: key)
    r.record("immediate", s.dictionary(forKey: key) as? [String: String])
    _ = s.synchronize()
    r.record("synchronized", s.dictionary(forKey: key) as? [String: String])
    ProbeRunLoop.run(for: 0.8)
    r.record("later", s.dictionary(forKey: key) as? [String: String])
}
