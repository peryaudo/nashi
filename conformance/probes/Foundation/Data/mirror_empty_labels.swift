// SPDX-License-Identifier: Apache-2.0
// Boundary: the children of an empty Data.
import Foundation
import ProbeKit

func probe_Foundation_Data_mirror_empty_labels(_ r: Recorder) {
    let m = Mirror(reflecting: Data())
    r.record("labels", m.children.map { $0.label ?? "<none>" })
}
