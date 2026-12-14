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

func probe_Foundation_SortDescriptor_properties_string(_ r: Recorder) {
    let descriptor = SortDescriptor(\Row.text, comparator: .localized, order: .reverse)
    r.record("key_path_absent", descriptor.keyPath == nil)
    r.record("key_path_matches", descriptor.keyPath == \Row.text)
    r.record("string_comparator_absent", descriptor.stringComparator == nil)
    r.record("localized_forward", descriptor.stringComparator == .localized)
}
