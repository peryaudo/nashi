// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSUbiquitousKeyValueStore_violet_morning_glade(_ r: Recorder) {
    let s = NSUbiquitousKeyValueStore.default
    let key = "nashi.kvs.violet_morning_glade"
    s.removeObject(forKey: key)
    defer { s.removeObject(forKey: key) }
    s.set("before", forKey: key)
    s.set(nil as [String: Any]?, forKey: key)
    r.record("remaining", s.object(forKey: key) as? String)
}
