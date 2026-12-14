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

func probe_Foundation_SortDescriptor_compile_descriptor_order(_ r: Recorder) {
    var comparator = SortDescriptor(\Row.key)
    let previous: SortOrder = comparator.order
    comparator.order = previous
    r.record("compiled", true)
}
