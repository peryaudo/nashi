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

func probe_Foundation_SortDescriptor_custom_key_path_order(_ r: Recorder) {
    let reverse = ComparableComparator<Int>(order: .reverse)
    let inherited = KeyPathComparator(\Row.key, comparator: reverse)
    let overridden = KeyPathComparator(\Row.key, comparator: reverse, order: .forward)
    let a = Row(key: 2)
    let b = Row(key: 3)
    r.record("results", [inherited.compare(a, b).rawValue, overridden.compare(a, b).rawValue])
}
