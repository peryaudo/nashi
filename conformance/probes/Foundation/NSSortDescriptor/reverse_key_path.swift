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

func probe_Foundation_NSSortDescriptor_reverse_key_path(_ r: Recorder) {
    let original = NSSortDescriptor(keyPath: \Person.age, ascending: true)
    let result = original.reversedSortDescriptor
    r.record("is_descriptor", result is NSSortDescriptor)
    guard let reversed = result as? NSSortDescriptor else { return }
    r.record("is_new", reversed !== original)
    r.record("key_matches", reversed.key == original.key)
    r.record("ascending", reversed.ascending)
    r.record("selector_matches", reversed.selector == original.selector)
    r.record("key_path_matches", reversed.keyPath == original.keyPath)
    r.record("comparison", reversed.compare(Person("a", 1), to: Person("b", 2)).rawValue)
    let twice = reversed.reversedSortDescriptor as? NSSortDescriptor
    r.record("twice_equals_original", twice?.isEqual(original))
}
