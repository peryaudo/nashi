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

func probe_Foundation_SortDescriptor_string_key_path_default_variant(_ r: Recorder) {
    let rows = ["p21", "p3", "p11"].map { Row(text: $0) }
    let comparator = KeyPathComparator(\Row.text)
    r.record("strings", rows.sorted(using: comparator).map(\.text))
}
