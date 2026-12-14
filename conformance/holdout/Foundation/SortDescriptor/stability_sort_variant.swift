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

func probe_Foundation_SortDescriptor_stability_sort_variant(_ r: Recorder) {
    let rows = (0..<53).map { Row(key: $0 % 4, other: $0) }
    var result = rows
    result.sort(using: KeyPathComparator(\Row.key))
    r.record("tags", result.map(\.other))
}
