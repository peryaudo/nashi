// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSUbiquitousKeyValueStore_quiet_sunset_hill(_ r: Recorder) {
    let s = NSUbiquitousKeyValueStore.default
    let key = "nashi.kvs.quiet_sunset_hill"
    s.removeObject(forKey: key)
    defer { s.removeObject(forKey: key) }
    s.set("before", forKey: key)
    s.set(nil as String?, forKey: key)
    r.record("remaining", s.object(forKey: key) as? String)
}
