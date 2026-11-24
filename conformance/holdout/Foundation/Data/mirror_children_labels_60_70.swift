// SPDX-License-Identifier: Apache-2.0
// The labels of the children at 60 and at 70 bytes.
import Foundation
import ProbeKit

func probe_Foundation_Data_mirror_children_labels_60_70(_ r: Recorder) {
    r.record("labels60", Mirror(reflecting: Data(count: 60)).children.map { $0.label ?? "<none>" })
    r.record("labels70", Mirror(reflecting: Data(count: 70)).children.map { $0.label ?? "<none>" })
}
