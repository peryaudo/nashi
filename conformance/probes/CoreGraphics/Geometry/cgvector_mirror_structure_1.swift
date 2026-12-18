// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_Geometry_cgvector_mirror_structure_1(_ r: Recorder) {
    let value: CGVector = CGVector(dx: 1.23456789, dy: -0.000012345)
    let mirror = Mirror(reflecting: value)
    r.record("labels", mirror.children.map { $0.label ?? "" })
    r.record("style", String(describing: mirror.displayStyle))
    r.record("subjectMatches", mirror.subjectType == CGVector.self)
    r.record("componentTypesMatch", mirror.children.map { type(of: $0.value) == CGFloat.self })
}
