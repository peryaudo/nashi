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

func probe_Foundation_NSSortDescriptor_compare_equal_values_other(_ r: Recorder) {
    let descriptor = NSSortDescriptor(key: "age", ascending: true)
    r.record("comparison", descriptor.compare(Person("d", 8), to: Person("e", 8)).rawValue)
}
