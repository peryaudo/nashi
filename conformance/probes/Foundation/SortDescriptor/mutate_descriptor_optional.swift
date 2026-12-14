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

func probe_Foundation_SortDescriptor_mutate_descriptor_optional(_ r: Recorder) {
    var comparator = SortDescriptor(\Row.optional)
    let before = comparator.compare(Row(), Row(optional: 2))
    comparator.order = .reverse
    r.record("results", [before.rawValue, comparator.compare(Row(), Row(optional: 2)).rawValue])
    r.record("reverse", comparator.order == .reverse)
}
