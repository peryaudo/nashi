// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

private final class Entry: NSObject {
    @objc dynamic var nick: String?

    init(_ nick: String?) {
        self.nick = nick
    }
}

func probe_Foundation_NSSortDescriptor_compare_comparator_nil_descending(_ r: Recorder) {
    var argumentKinds = Set<String>()
    func kind(_ value: Any) -> String {
        if value is NSNull { return "null" }
        if value is String { return "string" }
        let mirror = Mirror(reflecting: value)
        if mirror.displayStyle == .optional && mirror.children.isEmpty { return "nil" }
        return "other"
    }

    let descriptor = NSSortDescriptor(key: "nick", ascending: false, comparator: { lhs, rhs in
        let first = kind(lhs)
        let second = kind(rhs)
        argumentKinds.formUnion([first, second])
        if first == second { return .orderedSame }
        // Put the string first so a comparison through the block can differ from missing-first ordering.
        return first == "string" ? .orderedAscending : .orderedDescending
    })
    let missing = Entry(nil)
    let present = Entry("z")
    r.record("comparison", descriptor.compare(missing, to: present).rawValue)
    r.record("argument_kinds", argumentKinds.sorted())
}
