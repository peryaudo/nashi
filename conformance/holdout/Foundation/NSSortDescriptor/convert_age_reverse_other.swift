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

func probe_Foundation_NSSortDescriptor_convert_age_reverse_other(_ r: Recorder) {
    let people = [Person("d", 7), Person("b", 2), Person("c", 1)]
    let swift = SortDescriptor(\Person.age, order: .reverse)
    let descriptor = NSSortDescriptor(swift)
    let ordered = NSArray(array: people).sortedArray(using: [descriptor])
    r.record("key", descriptor.key)
    r.record("ascending", descriptor.ascending)
    r.record("selector", descriptor.selector.map(NSStringFromSelector))
    r.record("matches_swift_order", ordered.map { ($0 as! Person).name } == people.sorted(using: swift).map(\.name))
}
