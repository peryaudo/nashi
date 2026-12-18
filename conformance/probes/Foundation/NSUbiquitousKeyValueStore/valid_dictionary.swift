// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSUbiquitousKeyValueStore_valid_dictionary(_ r: Recorder) {
    let s = NSUbiquitousKeyValueStore.default
    let key = "nashi.kvs.valid_dictionary"
    s.removeObject(forKey: key)
    defer { s.removeObject(forKey: key) }
    s.set("previous", forKey: key)
    s.set(["x": "y"] as Any?, forKey: key)
    let result = s.object(forKey: key)
    r.record("present", result != nil)
    r.record("previous", result as? String == "previous")
    r.record("replacement", result.map { $0 is [String: String] })
}
