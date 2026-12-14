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

func probe_Foundation_SortDescriptor_mutate_descriptor_object(_ r: Recorder) {
    var comparator = SortDescriptor(\Entry.key)
    let before = comparator.compare(Entry(key: 1), Entry(key: 2))
    comparator.order = .reverse
    r.record("results", [before.rawValue, comparator.compare(Entry(key: 1), Entry(key: 2)).rawValue])
    r.record("reverse", comparator.order == .reverse)
}
