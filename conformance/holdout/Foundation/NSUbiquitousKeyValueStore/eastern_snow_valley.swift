// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSUbiquitousKeyValueStore_eastern_snow_valley(_ r: Recorder) {
    let s = NSUbiquitousKeyValueStore.default
    let key = "nashi.kvs.eastern_snow_valley"
    s.removeObject(forKey: key)
    defer { s.removeObject(forKey: key) }
    let other = NSUbiquitousKeyValueStore()
    defer { other.removeObject(forKey: key) }
    r.record("same", s === other)
    s.set("primary", forKey: key)
    r.record("fromDefault", other.string(forKey: key))
    other.set("secondary", forKey: key)
    r.record("fromOther", s.string(forKey: key))
}
