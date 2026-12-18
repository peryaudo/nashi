// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSUbiquitousKeyValueStore_invalid_dictionary(_ r: Recorder) {
    let s = NSUbiquitousKeyValueStore.default
    let key = "nashi.kvs.invalid_dictionary"
    s.removeObject(forKey: key)
    defer { s.removeObject(forKey: key) }
    s.set("previous", forKey: key)
    s.set([1: "x"] as Any?, forKey: key)
    let result = s.object(forKey: key)
    r.record("present", result != nil)
    r.record("previous", result as? String == "previous")
    r.record("replacement", result.map { $0 is [Int: String] })
}
