// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_Geometry_cgvector_mirror_0(_ r: Recorder) {
    let value = CGVector(dx: 2, dy: -3)
    let mirror = Mirror(reflecting: value)
    r.record("labels", mirror.children.map { $0.label ?? "" })
    r.record("types", mirror.children.map { String(reflecting: type(of: $0.value)) })
    r.record("style", String(describing: mirror.displayStyle))
    r.record("subject", String(reflecting: mirror.subjectType))
}
