// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSUbiquitousKeyValueStore_invalid_url(_ r: Recorder) {
    let s = NSUbiquitousKeyValueStore.default
    let key = "nashi.kvs.invalid_url"
    s.removeObject(forKey: key)
    defer { s.removeObject(forKey: key) }
    s.set("previous", forKey: key)
    s.set(URL(string: "https://example.invalid/")! as Any?, forKey: key)
    let result = s.object(forKey: key)
    r.record("present", result != nil)
    r.record("previous", result as? String == "previous")
    r.record("replacement", result.map { $0 is URL })
}
