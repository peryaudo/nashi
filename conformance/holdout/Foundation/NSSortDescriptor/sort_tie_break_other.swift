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

func probe_Foundation_NSSortDescriptor_sort_tie_break_other(_ r: Recorder) {
    let values = NSArray(array: [Person("d", 4), Person("a", 4), Person("e", 5), Person("b", 4)])
    let ordered = values.sortedArray(using: [NSSortDescriptor(key: "age", ascending: true), NSSortDescriptor(key: "name", ascending: false)])
    r.record("order", ordered.map { ($0 as! Person).name })
}
