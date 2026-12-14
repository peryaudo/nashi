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

func probe_Foundation_NSSortDescriptor_copy_key_path(_ r: Recorder) {
    let descriptor = NSSortDescriptor(keyPath: \Person.age, ascending: true)
    guard let copy = descriptor.copy(with: nil) as? NSSortDescriptor else {
        r.record("is_descriptor", false)
        return
    }
    r.record("is_descriptor", true)
    r.record("identical", copy === descriptor)
    r.record("equal", copy.isEqual(descriptor))
    r.record("key_path_matches", copy.keyPath == descriptor.keyPath)
}
