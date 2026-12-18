// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSUbiquitousKeyValueStore_invalid_object(_ r: Recorder) {
    let s = NSUbiquitousKeyValueStore.default
    let key = "nashi.kvs.invalid_object"
    s.removeObject(forKey: key)
    defer { s.removeObject(forKey: key) }
    s.set("previous", forKey: key)
    s.set(NSObject() as Any?, forKey: key)
    let result = s.object(forKey: key)
    r.record("present", result != nil)
    r.record("previous", result as? String == "previous")
    r.record("replacement", result.map { $0 is NSObject })
}
