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

func probe_Foundation_SortDescriptor_stability_sorted(_ r: Recorder) {
    let rows = (0..<43).map { Row(key: $0 % 3, other: $0) }
    let result = rows.sorted(using: KeyPathComparator(\Row.key))
    r.record("tags", result.map(\.other))
}
