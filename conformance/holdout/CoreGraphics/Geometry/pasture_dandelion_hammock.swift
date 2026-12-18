// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_Geometry_pasture_dandelion_hammock(_ r: Recorder) {
    let value: CGVector = CGVector(dx: -7.25, dy: 0.5)
    let mirror = Mirror(reflecting: value)
    r.record("labels", mirror.children.map { $0.label ?? "" })
    r.record("style", String(describing: mirror.displayStyle))
    r.record("subjectMatches", mirror.subjectType == CGVector.self)
    r.record("componentTypesMatch", mirror.children.map { type(of: $0.value) == CGFloat.self })
}
