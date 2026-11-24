// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: whether a long buffer has the same children.
import Foundation
import ProbeKit

func probe_Foundation_Data_mirror_children_labels_large(_ r: Recorder) {
    let m = Mirror(reflecting: Data(count: 200))
    r.record("labels", m.children.map { $0.label ?? "<none>" })
}
