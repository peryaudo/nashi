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

func probe_Foundation_SortDescriptor_compile_key_path_optional_order(_ r: Recorder) {
    let _: KeyPathComparator<Row> = KeyPathComparator(\Row.optional, comparator: ComparableComparator<Int>(), order: .reverse)
    r.record("compiled", true)
}
