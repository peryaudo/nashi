// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSUbiquitousKeyValueStore_string_removal(_ r: Recorder) {
    let s = NSUbiquitousKeyValueStore.default
    let key = "nashi.kvs.string_removal"
    s.removeObject(forKey: key)
    defer { s.removeObject(forKey: key) }
    s.set(String("hello"), forKey: key)
    s.removeObject(forKey: key)
    r.record("removed", s.string(forKey: key))
}
