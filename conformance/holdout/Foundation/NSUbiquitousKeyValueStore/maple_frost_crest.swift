// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSUbiquitousKeyValueStore_maple_frost_crest(_ r: Recorder) {
    let s = NSUbiquitousKeyValueStore.default
    let key = "nashi.kvs.maple_frost_crest"
    s.removeObject(forKey: key)
    defer { s.removeObject(forKey: key) }
    s.set("before", forKey: key)
    s.set(nil as Any?, forKey: key)
    r.record("remaining", s.object(forKey: key) as? String)
}
