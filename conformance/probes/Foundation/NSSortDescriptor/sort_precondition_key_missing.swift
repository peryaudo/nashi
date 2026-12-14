// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

private final class Person: NSObject {
    @objc dynamic var name: String
    @objc dynamic var age: Int
    @objc dynamic var nick: String?

    init(_ name: String, _ age: Int, nick: String? = nil) {
        self.name = name
        self.age = age
        self.nick = nick
    }
}

func probe_Foundation_NSSortDescriptor_sort_precondition_key_missing(_ r: Recorder) {
    let values = NSArray(array: [Person("a", 2), Person("b", 1)])
    let ordered = values.sortedArray(using: [NSSortDescriptor(key: "missing", ascending: true)])
    r.record("order", ordered.map { ($0 as! Person).name })
}
