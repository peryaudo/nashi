// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

private final class Person: NSObject {
    @objc dynamic var age = 1
}

func probe_Foundation_NSSortDescriptor_compare_key_precondition(_ r: Recorder) {
    let descriptor = NSSortDescriptor(key: "age", ascending: true)
    let getter = NSSelectorFromString(descriptor.key!)
    let first = Person()
    let second = NSObject()
    r.record("responds_to_getter", [first.responds(to: getter), second.responds(to: getter)])
}
