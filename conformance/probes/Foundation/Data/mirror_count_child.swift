// SPDX-License-Identifier: Apache-2.0
// The child labelled count, as text.
import Foundation
import ProbeKit

func probe_Foundation_Data_mirror_count_child(_ r: Recorder) {
    let m = Mirror(reflecting: Data([1, 2, 3]))
    let values = m.children.filter { $0.label == "count" }.map { String(describing: $0.value) }
    r.record("count", values)
}
