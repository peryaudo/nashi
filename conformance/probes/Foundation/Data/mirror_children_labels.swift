// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: the labels of the custom mirror's children.
import Foundation
import ProbeKit

func probe_Foundation_Data_mirror_children_labels(_ r: Recorder) {
    let m = Mirror(reflecting: Data([1, 2, 3]))
    r.record("labels", m.children.map { $0.label ?? "<none>" })
}
