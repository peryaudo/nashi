// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSUbiquitousKeyValueStore_object_removal(_ r: Recorder) {
    let s = NSUbiquitousKeyValueStore.default
    let key = "nashi.kvs.object_removal"
    s.removeObject(forKey: key)
    defer { s.removeObject(forKey: key) }
    s.set(("payload" as Any?), forKey: key)
    s.removeObject(forKey: key)
    r.record("removed", s.object(forKey: key) != nil)
}
