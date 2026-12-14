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

func probe_Foundation_SortDescriptor_optional_key_path_values(_ r: Recorder) {
    let comparator = KeyPathComparator(\Row.optional, comparator: ComparableComparator<Int>(order: .reverse))
    r.record("results", [
        comparator.compare(Row(optional: 2), Row(optional: 4)).rawValue,
        comparator.compare(Row(optional: 4), Row(optional: 4)).rawValue
    ])
}
