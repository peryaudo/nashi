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

func probe_Foundation_NSSortDescriptor_convert_name_reverse(_ r: Recorder) {
    let people = [Person("b", 3), Person("c", 1), Person("a", 2)]
    let swift = SortDescriptor(\Person.name, order: .reverse)
    let descriptor = NSSortDescriptor(swift)
    let ordered = NSArray(array: people).sortedArray(using: [descriptor])
    r.record("key", descriptor.key)
    r.record("ascending", descriptor.ascending)
    r.record("selector", descriptor.selector.map(NSStringFromSelector))
    r.record("matches_swift_order", ordered.map { ($0 as! Person).name } == people.sorted(using: swift).map(\.name))
}
