// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_Geometry_rect_mirror_structure_2(_ r: Recorder) {
    let value: CGRect = CGRect(x: CGFloat.nan, y: CGFloat.infinity, width: 2, height: 1)
    let mirror = Mirror(reflecting: value)
    r.record("labels", mirror.children.map { $0.label ?? "" })
    r.record("style", String(describing: mirror.displayStyle))
    r.record("subjectMatches", mirror.subjectType == CGRect.self)
    r.record("pointChildren", mirror.children.map { type(of: $0.value) == CGPoint.self })
    r.record("sizeChildren", mirror.children.map { type(of: $0.value) == CGSize.self })
}
