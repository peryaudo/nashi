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

func probe_Foundation_SortDescriptor_compile_type_SortDescriptor(_ r: Recorder) {
    _ = SortDescriptor<Row>.self
    r.record("compiled", true)
}
