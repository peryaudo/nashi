// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSUbiquitousKeyValueStore_nil_String(_ r: Recorder) {
    let s = NSUbiquitousKeyValueStore.default
    let key = "nashi.kvs.nil_String"
    s.removeObject(forKey: key)
    defer { s.removeObject(forKey: key) }
    s.set("previous", forKey: key)
    s.set(nil as String?, forKey: key)
    r.record("remaining", s.object(forKey: key) as? String)
}
