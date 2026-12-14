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

func probe_Foundation_SortDescriptor_sort_multiple(_ r: Recorder) {
    let rows = [Row(key: 1, other: 2), Row(key: 0, other: 3), Row(key: 1, other: 4)]
    let first = SortDescriptor(\Row.key)
    let second = SortDescriptor(\Row.other, order: .reverse)
    var result = rows
    result.sort(using: [first, second])
    r.record("tags", result.map(\.other))
}
