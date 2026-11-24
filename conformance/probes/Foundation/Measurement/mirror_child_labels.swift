// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Measurement_mirror_child_labels(_ r: Recorder) {
    let mirror = Measurement(value: 5, unit: UnitLength.kilometers).customMirror
    r.record("labels", mirror.children.map { $0.label ?? "<none>" })
}
