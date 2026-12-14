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

func probe_Foundation_SortDescriptor_empty_sort(_ r: Recorder) {
    let rows = [Row(key: 3), Row(key: 1), Row(key: 2)]
    let comparators: [KeyPathComparator<Row>] = []
    r.record("keys", rows.sorted(using: comparators).map(\.key))
}
