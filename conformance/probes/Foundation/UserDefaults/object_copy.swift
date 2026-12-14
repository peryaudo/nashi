// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_UserDefaults_object_copy(_ r: Recorder) {
    let d = UserDefaults(suiteName: "nashi.defaults.object_copy")!
    let key = "nashi.defaults.object_copy.value"
    defer { d.removeObject(forKey: key) }
    let input = NSMutableArray(array: ["original"])
    d.set(input, forKey: key)
    input.add("changed")
    let first = d.object(forKey: key)
    let second = d.object(forKey: key)
    r.record("contents", first as? [String])
    r.record("mutable", first is NSMutableArray)
    let firstObject = first as AnyObject?
    let secondObject = second as AnyObject?
    r.record("sameObject", firstObject != nil && firstObject === secondObject)
}
