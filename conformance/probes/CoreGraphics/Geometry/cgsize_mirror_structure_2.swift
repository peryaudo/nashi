// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_Geometry_cgsize_mirror_structure_2(_ r: Recorder) {
    let value: CGSize = CGSize(width: CGFloat.infinity, height: CGFloat.nan)
    let mirror = Mirror(reflecting: value)
    r.record("labels", mirror.children.map { $0.label ?? "" })
    r.record("style", String(describing: mirror.displayStyle))
    r.record("subjectMatches", mirror.subjectType == CGSize.self)
    r.record("componentTypesMatch", mirror.children.map { type(of: $0.value) == CGFloat.self })
}
