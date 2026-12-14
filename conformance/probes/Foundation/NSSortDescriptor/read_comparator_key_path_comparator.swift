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

func probe_Foundation_NSSortDescriptor_read_comparator_key_path_comparator(_ r: Recorder) {
    let descriptor = NSSortDescriptor(keyPath: \Person.age, ascending: false, comparator: { ($0 as! NSNumber).compare($1 as! NSNumber) })
    r.record("comparison", descriptor.comparator(NSNumber(value: 1), NSNumber(value: 2)).rawValue)
}
