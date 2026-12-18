// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSUbiquitousKeyValueStore_string_missing(_ r: Recorder) {
    let s = NSUbiquitousKeyValueStore.default
    let key = "nashi.kvs.string_missing"
    s.removeObject(forKey: key)
    defer { s.removeObject(forKey: key) }
    r.record("missing", s.string(forKey: key))
}
