// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSUbiquitousKeyValueStore_bool_missing(_ r: Recorder) {
    let s = NSUbiquitousKeyValueStore.default
    let key = "nashi.kvs.bool_missing"
    s.removeObject(forKey: key)
    defer { s.removeObject(forKey: key) }
    r.record("missing", s.bool(forKey: key))
}
