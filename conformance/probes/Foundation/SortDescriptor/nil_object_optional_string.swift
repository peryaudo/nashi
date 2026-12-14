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

func probe_Foundation_SortDescriptor_nil_object_optional_string(_ r: Recorder) {
    let value = Entry("a")
    let missing = Entry()
    value.optionalText = value.text
    for (label, order) in [("forward", SortOrder.forward), ("reverse", .reverse)] {
        let comparator = SortDescriptor(\Entry.optionalText, comparator: .lexical, order: order)
        r.record(label, [
            comparator.compare(missing, value).rawValue,
            comparator.compare(value, missing).rawValue,
            comparator.compare(missing, missing).rawValue
        ])
    }
}
