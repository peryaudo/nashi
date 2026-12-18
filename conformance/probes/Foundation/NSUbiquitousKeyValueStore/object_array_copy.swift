// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSUbiquitousKeyValueStore_object_array_copy(_ r: Recorder) {
    let s = NSUbiquitousKeyValueStore.default
    let key = "nashi.kvs.object_array_copy"
    s.removeObject(forKey: key)
    defer { s.removeObject(forKey: key) }
    let input = NSMutableArray(array: ["original"])
    s.set(input as Any?, forKey: key)
    input.add("changed")
    let first = s.object(forKey: key)
    let second = s.object(forKey: key)
    r.record("contents", first as? [String])
    r.record("mutable", first is NSMutableArray)
    let a = first as AnyObject?
    let b = second as AnyObject?
    r.record("same", a != nil && a === b)
}
