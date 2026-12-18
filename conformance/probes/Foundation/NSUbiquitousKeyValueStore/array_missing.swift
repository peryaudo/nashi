// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSUbiquitousKeyValueStore_array_missing(_ r: Recorder) {
    let s = NSUbiquitousKeyValueStore.default
    let key = "nashi.kvs.array_missing"
    s.removeObject(forKey: key)
    defer { s.removeObject(forKey: key) }
    r.record("missing", s.array(forKey: key) as? [String])
}
