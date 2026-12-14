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

func probe_Foundation_NSSortDescriptor_sort_optional_ascending_other(_ r: Recorder) {
    let values = NSArray(array: [Person("has", 1, nick: "m"), Person("nil", 2), Person("other", 3, nick: "e")])
    let ordered = values.sortedArray(using: [NSSortDescriptor(key: "nick", ascending: true)])
    r.record("order", ordered.map { ($0 as! Person).name })
}
