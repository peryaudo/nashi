// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

private struct Row {
    let key: Int
}

func probe_Foundation_SortDescriptor_compare_struct_key_path(_ r: Recorder) {
    let descriptor = SortDescriptor(\Row.key)
    r.record("comparison", descriptor.compare(Row(key: 1), Row(key: 2)).rawValue)
}
