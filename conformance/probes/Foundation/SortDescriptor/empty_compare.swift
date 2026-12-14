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

func probe_Foundation_SortDescriptor_empty_compare(_ r: Recorder) {
    let comparators: [KeyPathComparator<Row>] = []
    r.record("result", comparators.compare(Row(key: 2), Row(key: 1)).rawValue)
}
