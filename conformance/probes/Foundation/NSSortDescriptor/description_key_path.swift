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

func probe_Foundation_NSSortDescriptor_description_key_path(_ r: Recorder) {
    let descriptor = NSSortDescriptor(keyPath: \Person.age, ascending: true)
    func removeAddresses(_ text: String) -> String {
        text.replacingOccurrences(of: "0x[0-9a-fA-F]+", with: "<address>", options: .regularExpression)
    }
    r.record("description", removeAddresses(descriptor.description))
    r.record("debug_description", removeAddresses(descriptor.debugDescription))
    r.record("string_describing", removeAddresses(String(describing: descriptor)))
}
