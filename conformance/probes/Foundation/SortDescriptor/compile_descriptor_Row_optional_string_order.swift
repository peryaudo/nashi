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

private func make(_ path: any KeyPath<Row, String?> & Sendable) -> SortDescriptor<Row> {
    SortDescriptor(path, comparator: .lexical, order: .reverse)
}

func probe_Foundation_SortDescriptor_compile_descriptor_Row_optional_string_order(_ r: Recorder) {
    _ = make
    r.record("compiled", true)
}
