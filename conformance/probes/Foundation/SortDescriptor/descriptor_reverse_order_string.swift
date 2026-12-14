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

func probe_Foundation_SortDescriptor_descriptor_reverse_order_string(_ r: Recorder) {
    let reverse = String.StandardComparator(.lexical, order: .reverse)
    let descriptor = SortDescriptor(\Row.text, comparator: reverse)
    r.record("reverse", descriptor.order == .reverse)
    r.record("result", descriptor.compare(Row(text: "a"), Row(text: "b")).rawValue)
}
