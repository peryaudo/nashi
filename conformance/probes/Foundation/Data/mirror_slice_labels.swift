// SPDX-License-Identifier: Apache-2.0
// The labels, the count child, and the bytes child of a slice.
import Foundation
import ProbeKit

func probe_Foundation_Data_mirror_slice_labels(_ r: Recorder) {
    let d = Data([7, 8, 9, 10])
    let m = Mirror(reflecting: d[2...])
    r.record("labels", m.children.map { $0.label ?? "<none>" })
    r.record("count", m.children.filter { $0.label == "count" }.map { String(describing: $0.value) })
    r.record("bytes", m.children.filter { $0.label == "bytes" }.map { String(describing: $0.value) })
}
