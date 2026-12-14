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

private final class Outer: NSObject {
    @objc dynamic var inner: Person

    init(_ inner: Person) {
        self.inner = inner
    }
}

func probe_Foundation_NSSortDescriptor_sort_nested_object(_ r: Recorder) {
    let values = NSArray(array: [Outer(Person("a", 2)), Outer(Person("b", 1))])
    let ordered = values.sortedArray(using: [NSSortDescriptor(key: "inner.age", ascending: true)])
    r.record("order", ordered.map { ($0 as! Outer).inner.name })
}
