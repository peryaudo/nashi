// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSUbiquitousKeyValueStore_nil_Array(_ r: Recorder) {
    let s = NSUbiquitousKeyValueStore.default
    let key = "nashi.kvs.nil_Array"
    s.removeObject(forKey: key)
    defer { s.removeObject(forKey: key) }
    s.set("previous", forKey: key)
    s.set(nil as [Any]?, forKey: key)
    r.record("remaining", s.object(forKey: key) as? String)
}
