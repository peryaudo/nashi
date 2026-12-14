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

func probe_Foundation_SortDescriptor_tie_sort_variant(_ r: Recorder) {
    let comparators = [KeyPathComparator(\Row.key), KeyPathComparator(\Row.other, order: .reverse)]
    let a = Row(key: -1, other: 5)
    let b = Row(key: -1, other: 2)
    let c = Row(key: 1, other: 4)
    r.record("tags", [c, b, a].sorted(using: comparators).map(\.other))
}
