// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSUbiquitousKeyValueStore_wildflower_evening_pond(_ r: Recorder) {
    let s = NSUbiquitousKeyValueStore.default
    let key = "nashi.kvs.wildflower_evening_pond"
    s.removeObject(forKey: key)
    defer { s.removeObject(forKey: key) }
    s.set("before", forKey: key)
    s.set(nil as Data?, forKey: key)
    r.record("remaining", s.object(forKey: key) as? String)
}
