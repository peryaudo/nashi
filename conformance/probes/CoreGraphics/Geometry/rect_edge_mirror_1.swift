// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_Geometry_rect_edge_mirror_1(_ r: Recorder) {
    let value: CGRectEdge = .minYEdge
    let mirror = Mirror(reflecting: value)
    r.record("style", String(describing: mirror.displayStyle))
    r.record("labels", mirror.children.map { $0.label ?? "" })
    r.record("children", mirror.children.map { String(describing: $0.value) })
    r.record("subjectMatches", mirror.subjectType == CGRectEdge.self)
}
