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

func probe_Foundation_SortDescriptor_nil_key_path_optional_custom(_ r: Recorder) {
    let value = Row(optional: 1)
    let missing = Row()
    for (label, order) in [("forward", SortOrder.forward), ("reverse", .reverse)] {
        let comparator = KeyPathComparator(\Row.optional, comparator: ComparableComparator<Int>(), order: order)
        r.record(label, [
            comparator.compare(missing, value).rawValue,
            comparator.compare(value, missing).rawValue,
            comparator.compare(missing, missing).rawValue
        ])
    }
}
