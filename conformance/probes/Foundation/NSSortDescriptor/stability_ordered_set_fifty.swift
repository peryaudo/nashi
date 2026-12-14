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

func probe_Foundation_NSSortDescriptor_stability_ordered_set_fifty(_ r: Recorder) {
    let people = (0..<50).map { Person(String($0), $0 % 3) }
    let collection = NSOrderedSet(array: people)
    let descriptors = [NSSortDescriptor(key: "age", ascending: true)]
    let ordered = collection.sortedArray(using: descriptors).map { $0 as! Person }
    r.record("order", ordered.map(\.name))
}
