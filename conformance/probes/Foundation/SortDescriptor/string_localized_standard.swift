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

func probe_Foundation_SortDescriptor_string_localized_standard(_ r: Recorder) {
    let rows = ["a10", "a2", "a1"].map { Row(text: $0) }
    let comparator = SortDescriptor(\Row.text, comparator: .localizedStandard)
    r.record("strings", rows.sorted(using: comparator).map(\.text))
}
