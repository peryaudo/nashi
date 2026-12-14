// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

private struct Row {
    var key: Int = 0
    var other: Int = 0
    var optional: Int? = nil
    var text: String = ""
    var optionalText: String? = nil
}

func probe_Foundation_SortDescriptor_nil_descriptor_optional_string(_ r: Recorder) {
    let value = Row(optionalText: "a")
    let missing = Row()
    for (label, order) in [("forward", SortOrder.forward), ("reverse", .reverse)] {
        let comparator = SortDescriptor(\Row.optionalText, comparator: .lexical, order: order)
        r.record(label, [
            comparator.compare(missing, value).rawValue,
            comparator.compare(value, missing).rawValue,
            comparator.compare(missing, missing).rawValue
        ])
    }
}
