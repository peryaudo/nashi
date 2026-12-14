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

func probe_Foundation_NSSortDescriptor_equality_key_path(_ r: Recorder) {
    let first = NSSortDescriptor(key: "age", ascending: true)
    let second = NSSortDescriptor(keyPath: \Person.age, ascending: true)
    r.record("equal", first.isEqual(second))
    r.record("equal_hashes_when_equal", first.isEqual(second) ? first.hash == second.hash : nil)
}
