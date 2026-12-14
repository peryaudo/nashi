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

func probe_Foundation_SortDescriptor_equality_key_path(_ r: Recorder) {
    let base = KeyPathComparator(\Row.key)
    r.record("same", base == KeyPathComparator(\Row.key))
    r.record("order", base == KeyPathComparator(\Row.key, order: .reverse))
    r.record("path", base == KeyPathComparator(\Row.other))
    r.record("algorithm", KeyPathComparator(\Row.text, comparator: String.StandardComparator.lexical)
        == KeyPathComparator(\Row.text, comparator: String.StandardComparator.localizedStandard))
}
