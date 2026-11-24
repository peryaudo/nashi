// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Date_mirror_child_labels(_ r: Recorder) {
    let mirror = Date(timeIntervalSinceReferenceDate: 12.5).customMirror
    r.record("labels", mirror.children.map { $0.label })
    r.record("count", mirror.children.count)
}
