// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

private final class Entry: NSObject {
    @objc dynamic var key: Int = 0
    @objc dynamic var text: String = ""
    @objc dynamic var optionalText: String? = nil

    init(_ text: String = "", key: Int = 0) {
        self.text = text
        self.key = key
    }
}

func probe_Foundation_SortDescriptor_bridge_localized_case_insensitive_variant(_ r: Recorder) {
    let source = NSSortDescriptor(key: "text", ascending: false, selector: NSSelectorFromString("localizedCaseInsensitiveCompare:"))
    let descriptor = SortDescriptor(source, comparing: Entry.self)
    r.record("accepted", descriptor != nil)
    if let descriptor {
        let a = Entry("p11")
        let b = Entry("p2")
        r.record("forward", descriptor.order == .forward)
        r.record("directions", [descriptor.compare(a, b).rawValue, descriptor.compare(b, a).rawValue])
        r.record("sorted", [b, a].sorted(using: descriptor).map(\.text))
        r.record("has_key_path", descriptor.keyPath != nil)
        r.record("has_string_comparator", descriptor.stringComparator != nil)
    }
}
