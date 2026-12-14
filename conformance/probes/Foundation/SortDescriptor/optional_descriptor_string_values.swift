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

func probe_Foundation_SortDescriptor_optional_descriptor_string_values(_ r: Recorder) {
    let comparator = SortDescriptor(\Row.optionalText, comparator: .lexical, order: .reverse)
    r.record("results", [
        comparator.compare(Row(optionalText: "a"), Row(optionalText: "b")).rawValue,
        comparator.compare(Row(optionalText: "b"), Row(optionalText: "b")).rawValue
    ])
}
