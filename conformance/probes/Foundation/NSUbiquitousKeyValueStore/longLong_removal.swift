// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSUbiquitousKeyValueStore_longLong_removal(_ r: Recorder) {
    let s = NSUbiquitousKeyValueStore.default
    let key = "nashi.kvs.longLong_removal"
    s.removeObject(forKey: key)
    defer { s.removeObject(forKey: key) }
    s.set(Int64(9876543210), forKey: key)
    s.removeObject(forKey: key)
    r.record("removed", s.longLong(forKey: key))
}
