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

func probe_Foundation_SortDescriptor_equality_key_path_default(_ r: Recorder) {
    let implicit = KeyPathComparator(\Row.text)
    let explicit = KeyPathComparator(\Row.text, comparator: String.StandardComparator.localizedStandard)
    r.record("equal", implicit == explicit)
}
