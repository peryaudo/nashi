// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_Geometry_pasture_clover_hammock(_ r: Recorder) {
    let value: CGPoint = CGPoint(x: -7.25, y: 0.5)
    let mirror = Mirror(reflecting: value)
    r.record("labels", mirror.children.map { $0.label ?? "" })
    r.record("style", String(describing: mirror.displayStyle))
    r.record("subjectMatches", mirror.subjectType == CGPoint.self)
    r.record("componentTypesMatch", mirror.children.map { type(of: $0.value) == CGFloat.self })
}
