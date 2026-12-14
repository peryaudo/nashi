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

func probe_Foundation_SortDescriptor_equality_descriptor(_ r: Recorder) {
    let base = SortDescriptor(\Row.key)
    r.record("same", base == SortDescriptor(\Row.key))
    r.record("order", base == SortDescriptor(\Row.key, order: .reverse))
    r.record("path", base == SortDescriptor(\Row.other))
    r.record("algorithm", SortDescriptor(\Row.text, comparator: String.StandardComparator.lexical)
        == SortDescriptor(\Row.text, comparator: String.StandardComparator.localizedStandard))
}
