// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSUbiquitousKeyValueStore_array_wrong_kind(_ r: Recorder) {
    let s = NSUbiquitousKeyValueStore.default
    let key = "nashi.kvs.array_wrong_kind"
    s.removeObject(forKey: key)
    defer { s.removeObject(forKey: key) }
    s.set(["x": 1] as [String: Any], forKey: key)
    r.record("converted", s.array(forKey: key) as? [String])
}
