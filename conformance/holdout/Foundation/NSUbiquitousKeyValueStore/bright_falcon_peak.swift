// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSUbiquitousKeyValueStore_bright_falcon_peak(_ r: Recorder) {
    let s = NSUbiquitousKeyValueStore.default
    let key = "nashi.kvs.bright_falcon_peak"
    s.removeObject(forKey: key)
    defer { s.removeObject(forKey: key) }
    let input = NSMutableArray(array: ["start"])
    s.set(input as Any?, forKey: key)
    input.add("extra")
    let first = s.object(forKey: key)
    let second = s.object(forKey: key)
    r.record("contents", first as? [String])
    r.record("mutable", first is NSMutableArray)
    let a = first as AnyObject?
    let b = second as AnyObject?
    r.record("same", a != nil && a === b)
}
