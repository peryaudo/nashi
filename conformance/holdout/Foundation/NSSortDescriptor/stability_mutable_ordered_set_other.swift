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

func probe_Foundation_NSSortDescriptor_stability_mutable_ordered_set_other(_ r: Recorder) {
    let people = [Person("last", 3), Person("first", 3), Person("middle", 1)]
    let collection = NSMutableOrderedSet(array: people)
    let descriptors = [NSSortDescriptor(key: "age", ascending: true)]
    collection.sort(using: descriptors)
    let ordered = (0..<collection.count).map { collection.object(at: $0) as! Person }
    r.record("order", ordered.map(\.name))
}
