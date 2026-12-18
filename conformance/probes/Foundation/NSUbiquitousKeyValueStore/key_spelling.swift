// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSUbiquitousKeyValueStore_key_spelling(_ r: Recorder) {
    let s = NSUbiquitousKeyValueStore.default
    let keys = ["", "nashi.kvs.a.b", "nashi/kvs/a", "nashi kvs a", "@nashi.kvs", "nashi.kvs.é", "nashi.kvs.e\u{301}"]
    for key in keys { s.removeObject(forKey: key) }
    defer { for key in keys { s.removeObject(forKey: key) } }
    for (index, key) in keys.enumerated() { s.set(Int64(index + 1), forKey: key) }
    for (index, key) in keys.enumerated() { r.record(String(index), s.longLong(forKey: key)) }
}
