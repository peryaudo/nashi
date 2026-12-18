// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_Geometry_pasture_yarrow_hammock(_ r: Recorder) {
    let value: CGRect = CGRect(x: -5.5, y: 2, width: 0, height: -6)
    let mirror = Mirror(reflecting: value)
    r.record("labels", mirror.children.map { $0.label ?? "" })
    r.record("style", String(describing: mirror.displayStyle))
    r.record("subjectMatches", mirror.subjectType == CGRect.self)
    r.record("pointChildren", mirror.children.map { type(of: $0.value) == CGPoint.self })
    r.record("sizeChildren", mirror.children.map { type(of: $0.value) == CGSize.self })
}
