// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_UserDefaults_object_copy_variant(_ r: Recorder) {
    let d = UserDefaults(suiteName: "nashi.defaults.object-copy-variant")!
    let key = "nashi.defaults.object-copy-variant.key"
    defer { d.removeObject(forKey: key) }
    let input = NSMutableArray(array: ["one", "two"])
    d.set(input, forKey: key)
    input.add("three")
    let first = d.object(forKey: key)
    let second = d.object(forKey: key)
    r.record("contents", first as? [String])
    r.record("mutable", first is NSMutableArray)
    let firstObject = first as AnyObject?
    let secondObject = second as AnyObject?
    r.record("sameObject", firstObject != nil && firstObject === secondObject)
}
