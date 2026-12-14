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

func probe_Foundation_SortDescriptor_compile_key_path_key_comparator(_ r: Recorder) {
    let _: KeyPathComparator<Row> = KeyPathComparator(\Row.key, comparator: ComparableComparator<Int>())
    r.record("compiled", true)
}
