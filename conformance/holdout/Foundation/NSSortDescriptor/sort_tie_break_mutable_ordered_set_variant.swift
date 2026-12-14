// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

private final class Person: NSObject {
    @objc dynamic var name: String
    @objc dynamic var age: Int

    init(_ name: String, _ age: Int) {
        self.name = name
        self.age = age
    }
}

func probe_Foundation_NSSortDescriptor_sort_tie_break_mutable_ordered_set_variant(_ r: Recorder) {
    let values = NSMutableOrderedSet(array: [Person("z", 2), Person("x", 0), Person("w", 2), Person("y", 0)])
    let descriptors = [
        NSSortDescriptor(key: "age", ascending: true),
        NSSortDescriptor(key: "name", ascending: false),
    ]
    values.sort(using: descriptors)
    let ordered = (0..<values.count).map { values.object(at: $0) as! Person }
    r.record("order", ordered.map { $0.name })
}
